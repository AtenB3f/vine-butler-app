import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const screenshotBoundaryKey = ValueKey('screenshot');

bool get isScreenshotEnabled => Platform.environment['SCREENSHOTS'] == '1';

Widget screenshotFrame(Widget child) => RepaintBoundary(key: screenshotBoundaryKey, child: child);

Future<void> saveScreenshot(WidgetTester tester, String path, {String folder = 'test/screenshots/mock'}) async {
  if (!isScreenshotEnabled) { return; }

  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(screenshotBoundaryKey));

  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$folder/$path');

    image.dispose();
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
  });
}
