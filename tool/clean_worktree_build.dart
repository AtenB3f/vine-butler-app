import 'dart:io';

void main(List<String> args) {
  if (!Platform.isMacOS) { _fail('macOS에서만 실행합니다 (Xcode DerivedData 정리)'); }

  final isDelete = args.contains('--delete');
  final targets = args.where((arg) => arg != '--delete').map(_worktreeName).toSet();
  final worktreesDir = '${_repoRoot()}/.claude/worktrees/';
  final derivedDataDir = Directory('${Platform.environment['HOME']}/Library/Developer/Xcode/DerivedData');

  if (!derivedDataDir.existsSync()) {
    stdout.writeln('DerivedData 폴더가 없습니다: ${derivedDataDir.path}');
    return;
  }

  final folders = derivedDataDir.listSync().whereType<Directory>().where((dir) => _baseName(dir.path).startsWith('Runner-')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final removals = <(Directory, String, String)>[];

  for (final folder in folders) {
    final workspacePath = _workspacePath(folder);

    if (workspacePath == null) {
      removals.add((folder, 'info.plist 없음', '-'));
      continue;
    }

    if (!workspacePath.startsWith(worktreesDir)) { continue; }

    final name = workspacePath.substring(worktreesDir.length).split('/').first;

    if (targets.contains(name)) {
      removals.add((folder, '정리할 worktree', workspacePath));
    } else if (!Directory('$worktreesDir$name').existsSync()) {
      removals.add((folder, '없어진 worktree', workspacePath));
    }
  }

  if (removals.isEmpty) {
    stdout.writeln('지울 DerivedData가 없습니다');
    return;
  }

  final buffer = StringBuffer()
    ..writeln('| 폴더 | 용량 | 이유 | WorkspacePath |')
    ..writeln('|---|---|---|---|');

  var totalKb = 0;

  for (final (folder, reason, workspacePath) in removals) {
    final sizeKb = _sizeKb(folder);

    totalKb += sizeKb;
    buffer.writeln('| ${_baseName(folder.path)} | ${_formatSize(sizeKb)} | $reason | $workspacePath |');
  }

  buffer
    ..writeln('| **합계 ${removals.length}개** | **${_formatSize(totalKb)}** | | |')
    ..writeln();
  stdout.write(buffer);

  if (!isDelete) {
    stdout.writeln('지우려면 같은 인자에 --delete를 붙여 다시 실행');
    return;
  }

  for (final (folder, _, _) in removals) {
    if (folder.existsSync()) { folder.deleteSync(recursive: true); }
  }
  stdout.writeln('삭제 완료: ${removals.length}개, ${_formatSize(totalKb)}');
}

String _repoRoot() {
  final result = Process.runSync('git', ['rev-parse', '--path-format=absolute', '--git-common-dir']);

  if (result.exitCode != 0) { _fail('git 저장소 안에서 실행하세요'); }

  return File((result.stdout as String).trim()).parent.path;
}

String _worktreeName(String arg) => _baseName(arg.endsWith('/') ? arg.substring(0, arg.length - 1) : arg);

String _baseName(String path) => path.split('/').last;

String? _workspacePath(Directory folder) {
  final plist = File('${folder.path}/info.plist');

  if (!plist.existsSync()) { return null; }

  final result = Process.runSync('/usr/libexec/PlistBuddy', ['-c', 'Print :WorkspacePath', plist.path]);

  return result.exitCode == 0 ? (result.stdout as String).trim() : null;
}

int _sizeKb(Directory folder) {
  final result = Process.runSync('du', ['-sk', folder.path]);

  return int.tryParse((result.stdout as String).split('\t').first) ?? 0;
}

String _formatSize(int kb) {
  if (kb >= 1024 * 1024) { return '${(kb / 1024 / 1024).toStringAsFixed(1)}G'; }
  if (kb >= 1024) { return '${(kb / 1024).toStringAsFixed(0)}M'; }

  return '${kb}K';
}

Never _fail(String message) {
  stderr.writeln(message);
  exit(2);
}
