import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/components/page_transition.dart';

void main() {
  group('플랫폼별 전환', () {
    final builders = AppPageTransition.theme.builders;

    test('데스크톱이면 슬라이드 전환을 쓴다', () {
      expect(builders[TargetPlatform.macOS], isA<SlidePageTransitionsBuilder>());
      expect(builders[TargetPlatform.windows], isA<SlidePageTransitionsBuilder>());
    });

    test('모바일이면 플랫폼 기본 전환을 쓴다', () {
      expect(builders[TargetPlatform.iOS], isA<CupertinoPageTransitionsBuilder>());
      expect(builders[TargetPlatform.android], isA<PredictiveBackPageTransitionsBuilder>());
    });
  });

  testWidgets('데스크톱에서 화면을 열면 정해진 시간 동안 오른쪽에서 들어온다', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

    final navigatorKey = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        theme: ThemeData(pageTransitionsTheme: AppPageTransition.theme),
        home: const SizedBox.expand(),
      ),
    );

    navigatorKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => const SizedBox.expand(key: ValueKey('next'))));
    await tester.pump();
    await tester.pump(AppPageTransition.pageDuration ~/ 2);

    final transition = tester.widget<SlideTransition>(find.ancestor(of: find.byKey(const ValueKey('next')), matching: find.byType(SlideTransition)).first);

    expect(transition.position.value.dx, inExclusiveRange(0, 1));
    expect(transition.position.value.dy, 0);

    await tester.pump(AppPageTransition.pageDuration ~/ 2);

    expect(transition.position.value, Offset.zero);

    debugDefaultTargetPlatformOverride = null;
  });
}
