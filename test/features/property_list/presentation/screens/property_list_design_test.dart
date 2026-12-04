import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/property_list/presentation/screens/property_list_content.dart';
import 'package:vine_butler/features/property_list/viewmodel/property_list_vm.dart';

import '../../../../helpers/fakes/fixed_property_list_vm.dart';
import '../../../../helpers/golden.dart';
import '../../../../mock/mock.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpContent(WidgetTester tester, PropertyListViewState viewState) {
    return pumpGolden(
      tester,
      const PropertyListContent(),
      overrides: [propertyListVMProvider.overrideWith(() => FixedPropertyListVM(viewState))],
      size: const Size(375, 680),
    );
  }

  void expectBody2Medium(TextStyle? style) {
    expect(style?.fontSize, 15);
    expect(style?.height, closeTo(18 / 15, 0.001));
    expect(style?.fontWeight, FontWeight.w400);
    expect(style?.color, TextColor.medium);
  }

  testWidgets('empty: 안내 문구와 매물 등록하기 태그가 Figma 값과 같다', (tester) async {
    await pumpContent(tester, mockPropertyListEmpty);

    final message = find.text('등록된 매물이 없습니다.\n신규 매물을 등록해주세요!');
    final tag = find.byType(GrayTag);
    final tagBox = find.descendant(of: tag, matching: find.byType(Container));
    final decoration = tester.widget<Container>(tagBox).decoration as BoxDecoration;
    final messageRect = tester.getRect(message);
    final tagRect = tester.getRect(tag);

    expectBody2Medium(tester.widget<Text>(message).style);
    expect(tester.widget<Text>(message).textAlign, TextAlign.center);
    expectBody2Medium(tester.widget<Text>(find.text('매물 등록하기')).style);
    expect(decoration.color, BaseColor.light);
    expect(decoration.borderRadius, BorderRadius.circular(4));
    expect(tester.widget<Container>(tagBox).padding, const EdgeInsets.symmetric(vertical: 6, horizontal: 12));
    expect(tagRect.height, 30);
    expect(tagRect.top - messageRect.bottom, 24);
    expect(messageRect.height, 36);
    expect(messageRect.center.dx, 375 / 2);
    expect(tagRect.center.dx, 375 / 2);
    expect((messageRect.top + tagRect.bottom) / 2, closeTo((680 + 20 - 12) / 2, 0.5));
  });

  testWidgets('search_empty: 검색 결과 없음 문구만 보이고 등록 태그는 없다', (tester) async {
    await pumpContent(tester, mockPropertyListSearchEmpty);

    final message = find.text('검색 결과가 없습니다.\n다른 조건으로 검색해보세요.');

    expectBody2Medium(tester.widget<Text>(message).style);
    expect(tester.widget<Text>(message).textAlign, TextAlign.center);
    expect(find.byType(GrayTag), findsNothing);
  });
}
