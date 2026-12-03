import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  if (args.length != 2) { _fail('사용법: dart run tool/test_compare.dart <before.json> <after.json>'); }

  final before = _parseReport(File(args[0]));
  final after = _parseReport(File(args[1]));
  final files = {...before.keys, ...after.keys}.toList()..sort();
  final onlyBefore = <String>[];
  final onlyAfter = <String>[];
  final changed = <String>[];
  final failedAfter = <String>[];
  final buffer = StringBuffer()
    ..writeln('| 테스트 파일 | 전 통과 | 후 통과 | 전 실패 | 후 실패 | 이름 일치 |')
    ..writeln('|---|---|---|---|---|---|');

  var totalBefore = 0;
  var totalAfter = 0;

  for (final file in files) {
    final beforeTests = before[file] ?? const <String, List<String>>{};
    final afterTests = after[file] ?? const <String, List<String>>{};
    final passedBefore = _countPassed(beforeTests);
    final passedAfter = _countPassed(afterTests);
    final isSameNames = _sameNames(beforeTests, afterTests);

    totalBefore += passedBefore;
    totalAfter += passedAfter;

    for (final name in {...beforeTests.keys, ...afterTests.keys}) {
      final beforeResults = beforeTests[name];
      final afterResults = afterTests[name];
      final label = '$file: $name';

      if (beforeResults == null) {
        onlyAfter.add(label);
      } else if (afterResults == null) {
        onlyBefore.add(label);
      } else if (!_sameList(beforeResults, afterResults)) {
        changed.add('$label (${beforeResults.join(',')} → ${afterResults.join(',')})');
      }

      if (afterResults != null && afterResults.any(_isFailure)) { failedAfter.add(label); }
    }

    buffer.writeln('| $file | $passedBefore | $passedAfter | ${_count(beforeTests, _isFailure)} | ${_count(afterTests, _isFailure)} | ${isSameNames ? '같음' : '다름'} |');
  }

  buffer
    ..writeln('| **합계** | **$totalBefore** | **$totalAfter** | | | |')
    ..writeln();

  _writeList(buffer, '변경 전에만 있는 테스트', onlyBefore);
  _writeList(buffer, '변경 후에만 있는 테스트', onlyAfter);
  _writeList(buffer, '결과가 바뀐 테스트', changed);
  _writeList(buffer, '변경 후 실패한 테스트', failedAfter);

  final isSame = onlyBefore.isEmpty && onlyAfter.isEmpty && changed.isEmpty;

  buffer.writeln(isSame ? '결과: 변경 전과 같음' : '결과: 변경 전과 다름');
  stdout.write(buffer);

  if (!isSame) { exitCode = 1; }
}

const _passed = 'success';
const _skipped = 'skipped';

Map<String, Map<String, List<String>>> _parseReport(File file) {
  if (!file.existsSync()) { _fail('파일이 없습니다: ${file.path}'); }

  final suitePaths = <int, String>{};
  final testNames = <int, (String, String)>{};
  final report = <String, Map<String, List<String>>>{};

  for (final line in file.readAsLinesSync()) {
    final event = _decode(line);

    if (event == null) { continue; }

    switch (event['type']) {
      case 'suite':
        final suite = event['suite'] as Map<String, dynamic>;
        final path = suite['path'] as String?;

        if (path != null) { suitePaths[suite['id'] as int] = _relativeTestPath(path); }

      case 'testStart':
        final test = event['test'] as Map<String, dynamic>;
        final name = test['name'] as String;
        final path = suitePaths[test['suiteID'] as int];

        if (test['url'] == null && name.startsWith('loading ')) { continue; }
        if (path == null) { continue; }

        testNames[test['id'] as int] = (path, name);

      case 'testDone':
        final test = testNames[event['testID'] as int];

        if (test == null || event['hidden'] == true) { continue; }

        final (path, name) = test;
        final result = event['skipped'] == true ? _skipped : event['result'] as String;

        report.putIfAbsent(path, () => {}).putIfAbsent(name, () => []).add(result);
    }
  }

  if (report.isEmpty) { _fail('테스트 결과가 없습니다 (flutter test --reporter json 출력인지 확인): ${file.path}'); }

  return report;
}

Map<String, dynamic>? _decode(String line) {
  if (!line.startsWith('{')) { return null; }

  try {
    final decoded = jsonDecode(line);

    return decoded is Map<String, dynamic> ? decoded : null;
  } on FormatException {
    return null;
  }
}

String _relativeTestPath(String path) {
  final normalized = path.replaceAll(r'\', '/');

  if (normalized.startsWith('test/')) { return normalized; }

  final index = normalized.indexOf('/test/');

  return index < 0 ? normalized : normalized.substring(index + 1);
}

bool _isFailure(String result) => result == 'failure' || result == 'error';

int _count(Map<String, List<String>> tests, bool Function(String) matches) => tests.values.expand((results) => results).where(matches).length;

int _countPassed(Map<String, List<String>> tests) => _count(tests, (result) => result == _passed);

bool _sameNames(Map<String, List<String>> a, Map<String, List<String>> b) => a.length == b.length && a.keys.every((name) => b[name]?.length == a[name]!.length);

bool _sameList(List<String> a, List<String> b) => a.length == b.length && List.generate(a.length, (i) => a[i] == b[i]).every((same) => same);

void _writeList(StringBuffer buffer, String title, List<String> items) {
  if (items.isEmpty) { return; }

  buffer.writeln('### $title (${items.length})');
  for (final item in items) {
    buffer.writeln('- $item');
  }
  buffer.writeln();
}

Never _fail(String message) {
  stderr.writeln(message);
  exit(2);
}
