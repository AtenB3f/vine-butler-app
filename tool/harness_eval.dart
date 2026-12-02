import 'dart:convert';
import 'dart:io';

/// 하네스 버전 구간 기준 (.claude/skills/task-harness/SKILL.md "하네스 버전 태그")
///
/// - `harnessTagPattern`: 버전 태그. 태그가 붙은 커밋 시각부터 그 버전 구간
/// - `harnessPrefix`: 버전 태그가 하나도 없을 때만 쓰는 커밋 제목 접두어
const harnessTagPattern = 'refs/tags/harness/v*';
const harnessPrefix = 'harness:';
const baselineLabel = '기준선 (첫 하네스 버전 전)';

/// 모델별 토큰 단가 (USD / 100만 토큰, 2026-11-03 Anthropic API 가격 기준)
///
/// - 값 순서: 입력, 출력, 캐시 읽기
/// - 캐시 쓰기는 입력 단가의 5분 1.25배, 1시간 2배 (Fable 5.2는 가격표 값 10 / 16과 같음)
/// - fast 모드(`usage.speed == fast`)는 2배 (Claude Opus 5.5·Fable 5.2 가격표 기준)
/// - 표에 없는 모델은 비용 계산에서 빠지고 "확인 필요"에 표시됨 → 가격이 바뀌거나 새 모델을 쓰면 이 표를 고침
const modelPrices = {
  'claude-fable-5-2': [8.0, 40.0, 0.20],
  'claude-opus-5-5': [4.0, 20.0, 0.20],
  'claude-opus-5': [5.0, 25.0, 0.50],
  'claude-sonnet-5-5': [2.0, 10.0, 0.10],
  'claude-sonnet-5': [2.0, 10.0, 0.20],
  'claude-haiku-5-5': [0.10, 0.50, 0.01],
};
const fastMultiplier = 2.0;

/// cost-state(세션이 멈출 때 Claude Code가 남긴 실제 누적 비용)와 계산값 차이를 알릴 기준 비율 (보조 요청 누락으로 평소 약 9% 작게 나와 그보다 크게 잡음)
const costMismatchRatio = 0.15;

/// 활동 시간에서 빼는 대화 공백 (이보다 긴 공백은 자리를 비운 것으로 봄)
const idleGap = Duration(minutes: 10);

/// 사용자가 권한 요청을 직접 허락·거절한 결정 출처 (대화 기록 `permissionDecision.source`)
///
/// - `user_temporary`: 이번만 허락
/// - `user_permanent`: 항상 허락
/// - `user_reject`: 거절 (계획 수정 요청 포함)
const userAcceptSources = {'user_temporary', 'user_permanent'};
const userRejectSource = 'user_reject';
const planToolName = 'ExitPlanMode';
const autoModeName = 'auto';

/// 세션 지표 front matter 키 (`session` 명령 출력, .claude/rules/worklog.md "세션 지표")
const statKeys = ['tokens_input', 'tokens_output', 'active_minutes', 'elapsed_minutes', 'cost_usd', 'tool_calls', 'approvals', 'rejections', 'plan_revisions', 'auto_runs', 'hook_denies', 'hook_asks'];

/// 수정 분류 (.claude/rules/worklog.md "세션 지표")
const correctionKinds = ['규칙 위반', '문서 없음', '범위 이탈', '잘못 이해', '품질'];

Future<void> main(List<String> args) async {
  Directory.current = File.fromUri(Platform.script).parent.parent;

  final repoRoot = await _originalRepoRoot();
  final worklogDir = Directory('$repoRoot/.claude/worklog');
  final sessionsDir = Directory('${worklogDir.path}/sessions');
  final hookFile = File('${worklogDir.path}/hook-events.tsv');

  if (args.isNotEmpty && args.first == 'session') {
    stdout.write(_sessionCommand(repoRoot, args.length > 1 ? args[1] : null, hookFile));
    return;
  }

  if (!sessionsDir.existsSync()) { _fail('작업 기록이 없습니다: ${sessionsDir.path}'); }

  final warnings = <String>[];
  final records = sessionsDir
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.md'))
      .map((file) => _parseRecord(file, warnings))
      .whereType<SessionRecord>()
      .toList()
    ..sort((a, b) => a.started.compareTo(b.started));

  if (records.isEmpty) { _fail('지표(front matter)가 있는 작업 기록이 없습니다.'); }

  final transcripts = _loadTranscripts(repoRoot);
  final hookEvents = _loadHookEvents(hookFile);
  final periods = await _harnessPeriods();
  final metrics = records.map((record) => _measure(record, transcripts, hookEvents, warnings)).toList();

  stdout.writeln(_report(metrics, periods, warnings));
}

class SessionRecord {
  final String name;
  final String? sessionId;
  final DateTime started;
  final DateTime ended;
  final String skill;
  final String outcome;
  final int corrections;
  final String analyzeFirstPass;
  final List<String> correctionKindsFound;
  final Map<String, num> stats;

  const SessionRecord({
    required this.name,
    required this.sessionId,
    required this.started,
    required this.ended,
    required this.skill,
    required this.outcome,
    required this.corrections,
    required this.analyzeFirstPass,
    required this.correctionKindsFound,
    required this.stats,
  });
}

class AssistantTurn {
  final String sessionId;
  final String messageId;
  final DateTime time;
  final int inputTokens;
  final int outputTokens;
  final int toolCalls;
  final String model;
  final double? costUsd;

  const AssistantTurn(this.sessionId, this.messageId, this.time, this.inputTokens, this.outputTokens, this.toolCalls, this.model, this.costUsd);
}

class CostPoint {
  final double recordedUsd;
  final double calculatedUsd;

  const CostPoint(this.recordedUsd, this.calculatedUsd);
}

class Transcripts {
  final List<AssistantTurn> turns;
  final Map<String, List<CostPoint>> costs;

  const Transcripts(this.turns, this.costs);
}

class HookEvent {
  final DateTime time;
  final String sessionId;
  final String decision;

  const HookEvent(this.time, this.sessionId, this.decision);
}

class SessionMetrics {
  final SessionRecord record;
  final int inputTokens;
  final int outputTokens;
  final int toolCalls;
  final double? costUsd;
  final int hookDenies;
  final int hookAsks;
  final double minutes;
  final int? approvals;
  final int? planRevisions;
  final int? autoRuns;

  const SessionMetrics(this.record, this.inputTokens, this.outputTokens, this.toolCalls, this.costUsd, this.hookDenies, this.hookAsks, {required this.minutes, this.approvals, this.planRevisions, this.autoRuns});

  factory SessionMetrics.fromStats(SessionRecord record) {
    int count(String key) => (record.stats[key] ?? 0).toInt();

    return SessionMetrics(
      record,
      count('tokens_input'),
      count('tokens_output'),
      count('tool_calls'),
      record.stats['cost_usd']?.toDouble(),
      count('hook_denies'),
      count('hook_asks'),
      minutes: (record.stats['active_minutes'] ?? 0).toDouble(),
      approvals: count('approvals'),
      planRevisions: count('plan_revisions'),
      autoRuns: count('auto_runs'),
    );
  }
}

class SessionStats {
  int inputTokens = 0;
  int outputTokens = 0;
  double costUsd = 0;
  int toolCalls = 0;
  int approvals = 0;
  int rejections = 0;
  int planRevisions = 0;
  int autoRuns = 0;
  final unknownModels = <String>{};
  final times = <DateTime>[];
}

class HarnessPeriod {
  final DateTime start;
  final String label;

  const HarnessPeriod(this.start, this.label);
}

Future<String> _originalRepoRoot() async {
  final result = await Process.run('git', ['rev-parse', '--path-format=absolute', '--git-common-dir']);

  if (result.exitCode != 0) { _fail('git 저장소에서 실행해야 합니다.'); }

  return Directory((result.stdout as String).trim()).parent.path;
}

SessionRecord? _parseRecord(File file, List<String> warnings) {
  final name = file.uri.pathSegments.last;
  final lines = file.readAsLinesSync();

  if (lines.isEmpty || lines.first.trim() != '---') {
    warnings.add('$name: front matter 없음 (집계 제외)');
    return null;
  }

  final end = lines.indexWhere((line) => line.trim() == '---', 1);

  if (end < 0) {
    warnings.add('$name: front matter가 닫히지 않음 (집계 제외)');
    return null;
  }

  final fields = <String, String>{};

  for (final line in lines.sublist(1, end)) {
    final index = line.indexOf(':');

    if (index > 0) { fields[line.substring(0, index).trim()] = line.substring(index + 1).trim(); }
  }

  final started = DateTime.tryParse(fields['started'] ?? '');
  final ended = DateTime.tryParse(fields['ended'] ?? '');
  final corrections = int.tryParse(fields['corrections'] ?? '');

  if (started == null || ended == null || corrections == null) {
    warnings.add('$name: started·ended·corrections 중 값이 없거나 형식이 틀림 (집계 제외)');
    return null;
  }

  final kindPattern = RegExp(r'^- `?\[(.+?)\]');
  final correctionSection = lines.indexWhere((line) => line.startsWith('## 사용자가 고쳐 준 것'));
  final kinds = correctionSection < 0
      ? <String>[]
      : lines.skip(correctionSection + 1).takeWhile((line) => !line.startsWith('## ')).map((line) => kindPattern.firstMatch(line)?.group(1)).whereType<String>().toList();

  if (kinds.length != corrections) { warnings.add('$name: corrections($corrections)와 분류 줄 수(${kinds.length})가 다름'); }

  final sessionId = fields['session_id'];

  return SessionRecord(
    name: name,
    sessionId: sessionId == null || sessionId.isEmpty ? null : sessionId,
    started: started.toUtc(),
    ended: ended.toUtc(),
    skill: fields['skill'] ?? 'none',
    outcome: fields['outcome'] ?? '',
    corrections: corrections,
    analyzeFirstPass: fields['analyze_first_pass'] ?? 'none',
    correctionKindsFound: kinds,
    stats: {for (final key in statKeys) if (num.tryParse(fields[key] ?? '') != null) key: num.parse(fields[key]!)},
  );
}

/// 이 저장소(원래 폴더·worktree)의 대화 기록 폴더
///
/// - `~/.claude/projects/<경로의 / . 을 - 로 바꾼 이름>` (Claude Code 저장 규칙)
Transcripts _loadTranscripts(String repoRoot) {
  final projectsDir = Directory('${Platform.environment['HOME'] ?? ''}/.claude/projects');
  final turns = <AssistantTurn>[];
  final costs = <String, List<CostPoint>>{};

  if (!projectsDir.existsSync()) { return Transcripts(turns, costs); }

  for (final file in _transcriptFiles(repoRoot)) { _readTranscript(file, turns, costs); }

  return Transcripts(turns, costs);
}

List<File> _transcriptFiles(String repoRoot) {
  final projectsDir = Directory('${Platform.environment['HOME'] ?? ''}/.claude/projects');
  final prefix = repoRoot.replaceAll(RegExp(r'[/.]'), '-');

  if (!projectsDir.existsSync()) { return []; }

  return projectsDir
      .listSync()
      .whereType<Directory>()
      .where((dir) => dir.uri.pathSegments.where((s) => s.isNotEmpty).last.startsWith(prefix))
      .expand((dir) => dir.listSync().whereType<File>().where((file) => file.path.endsWith('.jsonl')))
      .toList();
}

void _readTranscript(File file, List<AssistantTurn> turns, Map<String, List<CostPoint>> costs) {
  final ownId = file.uri.pathSegments.last.replaceAll('.jsonl', '');
  final seenIds = <String>{};
  var calculated = 0.0;
  DateTime? lastTime;

  for (final line in file.readAsLinesSync()) {
    final Map<String, dynamic> entry;

    try {
      entry = jsonDecode(line) as Map<String, dynamic>;
    } on FormatException {
      continue;
    }

    final time = DateTime.tryParse(entry['timestamp'] as String? ?? '');

    if (time != null) { lastTime = time.toUtc(); }

    switch (entry['type']) {
      case 'assistant':
        final message = entry['message'] as Map<String, dynamic>?;
        final usage = message?['usage'] as Map<String, dynamic>?;

        if (message == null || usage == null || lastTime == null) { continue; }

        final content = message['content'];
        final toolCalls = content is List ? content.where((item) => item is Map && item['type'] == 'tool_use').length : 0;
        final input = ['input_tokens', 'cache_creation_input_tokens', 'cache_read_input_tokens'].fold<int>(0, (sum, key) => sum + ((usage[key] as num?)?.toInt() ?? 0));
        final model = message['model'] as String? ?? '';
        final messageId = message['id'] as String? ?? '';
        final cost = _turnCost(model, usage);

        if (seenIds.add(messageId)) { calculated += cost ?? 0; }

        turns.add(AssistantTurn(ownId, messageId, lastTime, input, (usage['output_tokens'] as num?)?.toInt() ?? 0, toolCalls, model, cost));

      case 'cost-state':
        final cost = (entry['totalCostUSD'] as num?)?.toDouble();

        if (entry['sessionId'] != ownId || cost == null) { continue; }

        costs.putIfAbsent(ownId, () => []).add(CostPoint(cost, calculated));
    }
  }
}

double? _turnCost(String model, Map<String, dynamic> usage) {
  final price = modelPrices[model];

  if (price == null) { return null; }

  int tokens(Map<String, dynamic>? source, String key) => (source?[key] as num?)?.toInt() ?? 0;

  final cacheCreation = usage['cache_creation'] as Map<String, dynamic>?;
  final cacheWrite = tokens(usage, 'cache_creation_input_tokens');
  final write1h = tokens(cacheCreation, 'ephemeral_1h_input_tokens');
  final write5m = cacheCreation == null ? cacheWrite : tokens(cacheCreation, 'ephemeral_5m_input_tokens');
  final cost = tokens(usage, 'input_tokens') * price[0] + tokens(usage, 'output_tokens') * price[1] + tokens(usage, 'cache_read_input_tokens') * price[2] + write5m * price[0] * 1.25 + write1h * price[0] * 2;
  final speed = usage['speed'] == 'fast' ? fastMultiplier : 1.0;

  return cost * speed / 1000000;
}

List<HookEvent> _loadHookEvents(File file) {
  if (!file.existsSync()) { return []; }

  return file.readAsLinesSync().map((line) => line.split('\t')).where((cols) => cols.length >= 3).map((cols) {
    final time = DateTime.tryParse(cols[0]);

    return time == null ? null : HookEvent(time.toUtc(), cols[1], cols[2]);
  }).whereType<HookEvent>().toList();
}

Future<List<HarnessPeriod>> _harnessPeriods() async {
  final tags = await Process.run('git', ['for-each-ref', harnessTagPattern, '--format=%(*committerdate:iso-strict)%09%(committerdate:iso-strict)%09%(refname:short)']);
  final tagPeriods = tags.exitCode != 0
      ? <HarnessPeriod>[]
      : (tags.stdout as String)
          .split('\n')
          .map((line) => line.split('\t'))
          .where((cols) => cols.length == 3)
          .map((cols) => HarnessPeriod(DateTime.parse(cols[0].isEmpty ? cols[1] : cols[0]).toUtc(), cols[2]))
          .toList();

  if (tagPeriods.isNotEmpty) { return tagPeriods..sort((a, b) => a.start.compareTo(b.start)); }

  final result = await Process.run('git', ['log', '--format=%cI%x09%s']);

  if (result.exitCode != 0) { return []; }

  return (result.stdout as String)
      .split('\n')
      .map((line) => line.split('\t'))
      .where((cols) => cols.length == 2 && cols[1].startsWith(harnessPrefix))
      .map((cols) => HarnessPeriod(DateTime.parse(cols[0]).toUtc(), cols[1]))
      .toList()
    ..sort((a, b) => a.start.compareTo(b.start));
}

SessionMetrics _measure(SessionRecord record, Transcripts transcripts, List<HookEvent> hookEvents, List<String> warnings) {
  if (record.stats.containsKey('tokens_output')) { return SessionMetrics.fromStats(record); }

  bool inWindow(DateTime time) => !time.isBefore(record.started) && !time.isAfter(record.ended);

  final sessionId = record.sessionId;
  final seen = <String>{};
  final turns = transcripts.turns.where((turn) => inWindow(turn.time) && (sessionId == null || turn.sessionId == sessionId)).where((turn) => turn.messageId.isEmpty || seen.add(turn.messageId)).toList();

  if (turns.isEmpty) { warnings.add('${record.name}: started~ended 안에 대화 기록이 없음 (토큰·도구 0으로 집계)'); }
  if (sessionId == null) { warnings.add('${record.name}: session_id 없음 → 같은 시간대 다른 세션의 토큰·비용·hook 기록이 섞일 수 있음'); }

  final hooks = hookEvents.where((event) => sessionId == null ? inWindow(event.time) : event.sessionId == sessionId && inWindow(event.time));

  return SessionMetrics(
    record,
    turns.fold(0, (sum, turn) => sum + turn.inputTokens),
    turns.fold(0, (sum, turn) => sum + turn.outputTokens),
    transcripts.turns.where((turn) => inWindow(turn.time) && (sessionId == null || turn.sessionId == sessionId)).fold(0, (sum, turn) => sum + turn.toolCalls),
    _windowCost(record, turns, transcripts, warnings),
    hooks.where((event) => event.decision == 'deny').length,
    hooks.where((event) => event.decision == 'ask').length,
    minutes: record.ended.difference(record.started).inSeconds / 60,
  );
}

/// started~ended 구간 비용 (응답별 토큰 × `modelPrices`)
///
/// - 단가표에 없는 모델 응답은 빠지고 "확인 필요"에 표시
/// - 세션이 멈출 때 남는 `cost-state`(Claude Code 실제 누적 비용)가 있으면, 그 시점까지의 계산값과 비교해 `costMismatchRatio`보다 차이 나면 표시
/// - 대화 기록에 남지 않는 호출(분류·요약 등 보조 요청)이 있어 계산값이 조금 작게 나옴 (2026-12-01 확인: 약 9%)
/// - fork 세션은 이전 세션 대화가 파일에 복사돼 계산값이 크게 나올 수 있음
double? _windowCost(SessionRecord record, List<AssistantTurn> turns, Transcripts transcripts, List<String> warnings) {
  if (turns.isEmpty) { return null; }

  final unknownModels = turns.where((turn) => turn.costUsd == null).map((turn) => turn.model).toSet();

  if (unknownModels.isNotEmpty) { warnings.add('${record.name}: 단가표에 없는 모델 ${unknownModels.join(', ')} → 해당 응답은 비용에서 빠짐 (`modelPrices` 갱신 필요)'); }

  final cost = turns.fold(0.0, (sum, turn) => sum + (turn.costUsd ?? 0));
  final point = transcripts.costs[record.sessionId]?.last;

  if (point == null || point.recordedUsd <= 0) { return cost; }

  final gap = (point.calculatedUsd - point.recordedUsd) / point.recordedUsd;

  if (gap.abs() > costMismatchRatio) { warnings.add('${record.name}: 참고) 세션 계산 비용 ${point.calculatedUsd.toStringAsFixed(2)} / Claude Code 기록 ${point.recordedUsd.toStringAsFixed(2)} USD (${(gap * 100).round()}%), 차이가 크면 `modelPrices` 확인'); }

  return cost;
}

/// 한 세션의 지표를 front matter 줄로 출력 (`task-*` 마무리 단계에서 기록에 붙여 넣음)
///
/// - 세션 id가 없으면 이 저장소(원래 폴더·worktree) 대화 기록 중 가장 최근에 바뀐 파일 (= 지금 명령을 실행한 세션, 다른 세션이 동시에 일하면 틀릴 수 있음)
/// - 도구 호출은 도구 id 기준으로 셈 (한 응답이 여러 줄로 나뉘어 저장됨)
/// - 다른 세션에서 복사된 줄(fork)은 `sessionId`가 달라 빠짐
String _sessionCommand(String repoRoot, String? sessionId, File hookFile) {
  final files = _transcriptFiles(repoRoot);
  final candidates = sessionId == null
      ? (files.toList()..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()))).take(1)
      : files.where((file) => file.uri.pathSegments.last == '$sessionId.jsonl');

  if (candidates.isEmpty) { _fail('대화 기록을 찾지 못했습니다: ${sessionId ?? Directory.current.path}'); }

  final file = candidates.first;
  final id = file.uri.pathSegments.last.replaceAll('.jsonl', '');
  final stats = _sessionStats(file, id);
  final hooks = _loadHookEvents(hookFile).where((event) => event.sessionId == id);
  final elapsed = stats.times.isEmpty ? Duration.zero : stats.times.last.difference(stats.times.first);
  var active = Duration.zero;

  for (var i = 1; i < stats.times.length; i++) {
    final gap = stats.times[i].difference(stats.times[i - 1]);

    if (gap <= idleGap) { active += gap; }
  }

  final values = <String, Object>{
    'tokens_input': stats.inputTokens,
    'tokens_output': stats.outputTokens,
    'active_minutes': (active.inSeconds / 60).round(),
    'elapsed_minutes': (elapsed.inSeconds / 60).round(),
    'cost_usd': stats.costUsd.toStringAsFixed(2),
    'tool_calls': stats.toolCalls,
    'approvals': stats.approvals,
    'rejections': stats.rejections,
    'plan_revisions': stats.planRevisions,
    'auto_runs': stats.autoRuns,
    'hook_denies': hooks.where((event) => event.decision == 'deny').length,
    'hook_asks': hooks.where((event) => event.decision == 'ask').length,
  };
  final buffer = StringBuffer('session_id: $id\n');

  for (final key in statKeys) { buffer.writeln('$key: ${values[key]}'); }
  if (stats.unknownModels.isNotEmpty) { stderr.writeln('단가표에 없는 모델 ${stats.unknownModels.join(', ')} → 비용에서 빠짐 (`modelPrices` 갱신 필요)'); }

  return buffer.toString();
}

SessionStats _sessionStats(File file, String id) {
  final stats = SessionStats();
  final seenIds = <String>{};
  final toolNames = <String, String>{};
  var mode = '';

  for (final line in file.readAsLinesSync()) {
    final Map<String, dynamic> entry;

    try {
      entry = jsonDecode(line) as Map<String, dynamic>;
    } on FormatException {
      continue;
    }

    if (entry['sessionId'] != id) { continue; }

    final time = DateTime.tryParse(entry['timestamp'] as String? ?? '');

    if (time != null && (entry['type'] == 'user' || entry['type'] == 'assistant')) { stats.times.add(time.toUtc()); }

    switch (entry['type']) {
      case 'assistant':
        final message = entry['message'] as Map<String, dynamic>?;
        final usage = message?['usage'] as Map<String, dynamic>?;
        final content = message?['content'];

        if (content is List) {
          for (final item in content.whereType<Map>().where((item) => item['type'] == 'tool_use')) { toolNames[item['id'] as String? ?? ''] = item['name'] as String? ?? ''; }
        }

        if (message == null || usage == null || !seenIds.add(message['id'] as String? ?? '')) { continue; }

        final model = message['model'] as String? ?? '';
        final cost = _turnCost(model, usage);

        if (cost == null) { stats.unknownModels.add(model); }

        stats
          ..inputTokens += ['input_tokens', 'cache_creation_input_tokens', 'cache_read_input_tokens'].fold<int>(0, (sum, key) => sum + ((usage[key] as num?)?.toInt() ?? 0))
          ..outputTokens += (usage['output_tokens'] as num?)?.toInt() ?? 0
          ..costUsd += cost ?? 0;

      case 'user':
        final permissionMode = entry['permissionMode'] as String?;

        if (permissionMode != null) { mode = permissionMode; }

        final decision = entry['permissionDecision'];

        if (decision is! Map) { continue; }

        final content = (entry['message'] as Map<String, dynamic>?)?['content'];
        final toolUseId = content is List ? content.whereType<Map>().map((item) => item['tool_use_id']).whereType<String>().firstOrNull : null;
        final isPlan = toolNames[toolUseId] == planToolName;
        final source = decision['source'];

        if (decision['decision'] == 'accept' && userAcceptSources.contains(source)) { stats.approvals++; }
        if (decision['decision'] == 'reject' && source == userRejectSource) { isPlan ? stats.planRevisions++ : stats.rejections++; }
        if (decision['decision'] == 'accept' && mode == autoModeName) { stats.autoRuns++; }
    }
  }

  stats
    ..toolCalls = toolNames.length
    ..times.sort();

  return stats;
}

String _report(List<SessionMetrics> metrics, List<HarnessPeriod> periods, List<String> warnings) {
  String periodOf(SessionMetrics metric) => periods.lastWhere((period) => !period.start.isAfter(metric.record.started), orElse: () => HarnessPeriod(DateTime(0), baselineLabel)).label;

  final groups = <String, List<SessionMetrics>>{};

  for (final metric in metrics) { groups.putIfAbsent(periodOf(metric), () => []).add(metric); }

  final buffer = StringBuffer()
    ..writeln('# 하네스 지표')
    ..writeln()
    ..writeln(periods.any((period) => period.label.startsWith('harness/v')) ? '구간은 `harness/vX.Y` 태그가 붙은 커밋 시각 기준. 세션 수가 적은 구간은 경향으로만 볼 것.' : '버전 태그가 없어 `$harnessPrefix` 커밋 시각 기준으로 나눔. 세션 수가 적은 구간은 경향으로만 볼 것.')
    ..writeln()
    ..writeln('| 구간 | 세션 | 완료율 | 재작업 | 수정/세션 | analyze 첫 통과 | hook 차단/확인 | 시간(분)/세션 | 입력 토큰/세션 | 출력 토큰/세션 | 도구 호출/세션 | 비용(USD)/세션 | 허락/세션 | 계획 수정/세션 | 자동 실행/세션 |')
    ..writeln('|---|---|---|---|---|---|---|---|---|---|---|---|---|---|');

  for (final entry in groups.entries) {
    final items = entry.value;
    final count = items.length;
    final analyzed = items.where((m) => m.record.analyzeFirstPass != 'none').toList();
    final costed = items.map((m) => m.costUsd).whereType<double>().toList();

    String avg(num Function(SessionMetrics) pick) => (items.fold<num>(0, (sum, m) => sum + pick(m)) / count).toStringAsFixed(1);
    String avgOf(int? Function(SessionMetrics) pick) {
      final values = items.map(pick).whereType<int>().toList();

      return values.isEmpty ? '-' : (values.reduce((a, b) => a + b) / values.length).toStringAsFixed(1);
    }

    final row = [
      entry.key,
      '$count',
      _percent(items.where((m) => m.record.outcome == 'done').length, count),
      '${items.where((m) => m.record.outcome == 'reworked').length}',
      avg((m) => m.record.corrections),
      analyzed.isEmpty ? '-' : _percent(analyzed.where((m) => m.record.analyzeFirstPass == 'true').length, analyzed.length),
      '${items.fold(0, (sum, m) => sum + m.hookDenies)}/${items.fold(0, (sum, m) => sum + m.hookAsks)}',
      avg((m) => m.minutes),
      avg((m) => m.inputTokens),
      avg((m) => m.outputTokens),
      avg((m) => m.toolCalls),
      costed.isEmpty ? '-' : (costed.reduce((a, b) => a + b) / costed.length).toStringAsFixed(2),
      avgOf((m) => m.approvals),
      avgOf((m) => m.planRevisions),
      avgOf((m) => m.autoRuns),
    ];

    buffer.writeln('| ${row.join(' | ')} |');
  }

  buffer
    ..writeln()
    ..writeln('## 수정 분류')
    ..writeln()
    ..writeln('| 구간 | ${correctionKinds.join(' | ')} | 기타 |')
    ..writeln('|---|${List.filled(correctionKinds.length + 1, '---').join('|')}|');

  for (final entry in groups.entries) {
    final kinds = entry.value.expand((m) => m.record.correctionKindsFound).toList();
    final counts = correctionKinds.map((kind) => kinds.where((found) => found == kind).length);
    final others = kinds.where((found) => !correctionKinds.contains(found)).length;

    buffer.writeln('| ${entry.key} | ${counts.join(' | ')} | $others |');
  }

  if (warnings.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln('## 확인 필요')
      ..writeln();

    for (final warning in warnings) { buffer.writeln('- $warning'); }
  }

  return buffer.toString();
}

String _percent(int part, int total) => total == 0 ? '-' : '${(part * 100 / total).round()}%';

Never _fail(String message) {
  stderr.writeln(message);
  exit(1);
}
