import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/core/router/app_router.dart';

void main() {
  Future<Page<void>> buildPage(WidgetTester tester, GoRouteData route, String location) async {
    late Page<void> page;

    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: location,
          pageBuilder: (context, state) {
            page = route.buildPage(context, state);

            return MaterialPage<void>(child: const SizedBox.shrink());
          },
        ),
      ],
    );

    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    return page;
  }

  testWidgets('데스크톱이면 등록 탭은 탭 전환처럼 페이드로 열린다', (tester) async {
    final page = await buildPage(tester, const ApplyPropertyRoute(), const ApplyPropertyRoute().location);

    expect(page, isA<CustomTransitionPage<void>>());
  });

  testWidgets('등록 다음 단계는 슬라이드로 열린다', (tester) async {
    final page = await buildPage(tester, const ApplyPropertyAddressRoute(), const ApplyPropertyAddressRoute().location);

    expect(page, isA<MaterialPage<void>>());
  });
}
