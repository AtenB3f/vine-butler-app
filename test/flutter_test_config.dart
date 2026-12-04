import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  goldenFileComparator = LocalFileComparator(Uri.file('${Directory.current.path}/test/goldens/flutter_test_config.dart'));
  await testMain();
}
