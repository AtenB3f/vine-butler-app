import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/components/fade_navigation.dart';
import 'package:vine_butler/components/page_transition.dart';

void main() {
  const branchKeys = [ValueKey('property'), ValueKey('home'), ValueKey('map')];

  Future<void> pump(WidgetTester tester, int currentIndex, {Set<int> instantIndexes = const {}}) {
    return tester.pumpWidget(
      MaterialApp(
        home: FadeNavigation(
          currentIndex: currentIndex,
          instantIndexes: instantIndexes,
          children: [for (final key in branchKeys) _Branch(key: key)],
        ),
      ),
    );
  }

  double opacityOf(WidgetTester tester, Key key) {
    final transition = tester.widget<FadeTransition>(find.ancestor(of: find.byKey(key), matching: find.byType(FadeTransition)).first);

    return transition.opacity.value;
  }

  testWidgets('처음에는 현재 탭만 보인다', (tester) async {
    await pump(tester, 1);

    expect(find.byKey(branchKeys[1]), findsOneWidget);
    expect(find.byKey(branchKeys[0]), findsNothing);
    expect(find.byKey(branchKeys[2]), findsNothing);
    expect(opacityOf(tester, branchKeys[1]), 1);
  });

  testWidgets('탭이 바뀌면 이전 탭은 사라지고 새 탭은 나타나며 끝나면 새 탭만 보인다', (tester) async {
    await pump(tester, 0);
    await pump(tester, 2);
    await tester.pump(AppPageTransition.fadeDuration ~/ 2);

    expect(find.byKey(branchKeys[0]), findsOneWidget);
    expect(find.byKey(branchKeys[2]), findsOneWidget);
    expect(opacityOf(tester, branchKeys[2]), inExclusiveRange(0, 1));
    expect(opacityOf(tester, branchKeys[0]), inExclusiveRange(0, 1));

    await tester.pumpAndSettle();

    expect(find.byKey(branchKeys[0]), findsNothing);
    expect(find.byKey(branchKeys[2]), findsOneWidget);
    expect(opacityOf(tester, branchKeys[2]), 1);
  });

  testWidgets('탭을 오가도 각 탭의 상태가 유지된다', (tester) async {
    await pump(tester, 0);

    final propertyState = tester.state(find.byKey(branchKeys[0]));

    await pump(tester, 1);
    await tester.pumpAndSettle();
    await pump(tester, 0);
    await tester.pumpAndSettle();

    expect(tester.state(find.byKey(branchKeys[0])), same(propertyState));
  });

  testWidgets('현재 탭이 아니면 애니메이션 ticker를 멈춘다', (tester) async {
    await pump(tester, 0);
    await pump(tester, 1);
    await tester.pumpAndSettle();

    final property = tester.element(find.byKey(branchKeys[0], skipOffstage: false));
    final home = tester.element(find.byKey(branchKeys[1]));

    expect(TickerMode.valuesOf(property).enabled, isFalse);
    expect(TickerMode.valuesOf(home).enabled, isTrue);
  });

  group('즉시 전환 탭', () {
    testWidgets('즉시 전환 탭으로 가면 이전 탭이 바로 사라지고 새 탭이 바로 보인다', (tester) async {
      await pump(tester, 0, instantIndexes: {2});
      await pump(tester, 2, instantIndexes: {2});
      await tester.pump();

      expect(find.byKey(branchKeys[0]), findsNothing);
      expect(opacityOf(tester, branchKeys[2]), 1);
    });

    testWidgets('즉시 전환 탭에서 나가면 이전 탭이 바로 사라지고 새 탭이 바로 보인다', (tester) async {
      await pump(tester, 2, instantIndexes: {2});
      await pump(tester, 0, instantIndexes: {2});
      await tester.pump();

      expect(find.byKey(branchKeys[2]), findsNothing);
      expect(opacityOf(tester, branchKeys[0]), 1);
    });

    testWidgets('페이드 중에 즉시 전환 탭으로 가면 페이드를 멈추고 바로 바꾼다', (tester) async {
      await pump(tester, 0, instantIndexes: {2});
      await pump(tester, 1, instantIndexes: {2});
      await tester.pump(AppPageTransition.fadeDuration ~/ 2);
      await pump(tester, 2, instantIndexes: {2});
      await tester.pump();

      expect(find.byKey(branchKeys[0]), findsNothing);
      expect(find.byKey(branchKeys[1]), findsNothing);
      expect(opacityOf(tester, branchKeys[2]), 1);
    });
  });
}

class _Branch extends StatefulWidget {
  const _Branch({super.key});

  @override
  State<_Branch> createState() => _BranchState();
}

class _BranchState extends State<_Branch> {
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
