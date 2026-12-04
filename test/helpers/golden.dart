import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

const mobileSize = Size(390, 844);
const desktopSize = Size(1280, 800);
const tallMobileSize = Size(390, 1600);
const tallDesktopSize = Size(1280, 1400);

Future<void> loadAppFonts() async {
  final loader = FontLoader('Pretendard');

  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/Pretendard-$weight.otf'));
  }

  await loader.load();
}

Future<void> pumpGolden(WidgetTester tester, Widget child, {required List<Override> overrides, Size size = mobileSize}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Pretendard'),
        home: child,
      ),
    ),
  );
  await settleGolden(tester);
}

Future<void> settleGolden(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  await tester.pumpAndSettle();
}
