import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/page_transition.dart';
import 'package:vine_butler/core/router/app_route_data.dart';

void main() {
  Future<GoRouter> pumpRouter(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/first',
      routes: [
        GoRoute(path: '/first', pageBuilder: const _TextRoute('first').buildPage),
        GoRoute(path: '/second/:id', pageBuilder: const _TextRoute('second').buildPage),
        GoRoute(path: '/fade', pageBuilder: (context, state) => AppRouteData.fadePage(state, const Text('fade'))),
      ],
    );

    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(theme: ThemeData(pageTransitionsTheme: AppPageTransition.theme), routerConfig: router));
    await tester.pumpAndSettle();

    return router;
  }

  testWidgets('경로 정보를 담은 MaterialPage로 화면을 연다', (tester) async {
    final router = await pumpRouter(tester);

    router.push('/second/a?tab=1');
    await tester.pumpAndSettle();

    final route = ModalRoute.of(tester.element(find.text('second')))!;

    expect(route, isA<MaterialRouteTransitionMixin<void>>());
    expect(route.settings.name, '/second/:id');
    expect(route.settings.arguments, {'id': 'a', 'tab': '1'});
  });

  testWidgets('데스크톱이면 테마의 슬라이드 전환으로 화면이 나타난다', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

    final router = await pumpRouter(tester);

    router.push('/second/a');
    await tester.pump();
    await tester.pump(AppPageTransition.pageDuration ~/ 2);

    final transition = tester.widget<SlideTransition>(find.ancestor(of: find.text('second'), matching: find.byType(SlideTransition)).first);

    expect(transition.position.value.dx, inExclusiveRange(0, 1));

    await tester.pumpAndSettle();

    expect(transition.position.value, Offset.zero);

    debugDefaultTargetPlatformOverride = null;
  });
  testWidgets('fadePage는 플랫폼과 상관없이 페이드로 화면을 연다', (tester) async {
    final router = await pumpRouter(tester);

    router.go('/fade');
    await tester.pump();
    await tester.pump(AppPageTransition.fadeDuration ~/ 2);

    final transition = tester.widget<FadeTransition>(find.ancestor(of: find.text('fade'), matching: find.byType(FadeTransition)).first);

    expect(transition.opacity.value, inExclusiveRange(0, 1));

    await tester.pumpAndSettle();

    expect(transition.opacity.value, 1);
  });
}

class _TextRoute extends AppRouteData {
  const _TextRoute(this.text);

  final String text;

  @override
  Widget build(BuildContext context, GoRouterState state) => Text(text);
}
