import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/components/components.dart';

import '../../../../helpers/golden.dart';
import '../../../../mock/mock.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpDialog(WidgetTester tester) async {
    tester.view.physicalSize = mobileSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Pretendard'),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(child: TextButton(onPressed: () => showAppAlertDialog(context, mockPropertyDetailCallOwner.dialog), child: const Text('open'))),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settleGolden(tester);
  }

  testWidgets('제목은 시안 header3(18/26, 700)·TextColor.dark와 같다', (tester) async {
    await pumpDialog(tester);

    final style = tester.widget<Text>(find.text('홍길동님에게 전화를 걸까요?')).style;

    expect(style?.fontSize, 18);
    expect(style?.height, closeTo(26 / 18, 0.001));
    expect(style?.fontWeight, FontWeight.w700);
    expect(style?.color, TextColor.dark);
  });

  testWidgets('안내 문구는 시안 body2(15/18, 400)·TextColor.medium과 같다', (tester) async {
    await pumpDialog(tester);

    final style = tester.widget<Text>(find.text('010-1234-5678 번호로 연결합니다.')).style;

    expect(style?.fontSize, 15);
    expect(style?.height, closeTo(18 / 15, 0.001));
    expect(style?.fontWeight, FontWeight.w400);
    expect(style?.color, TextColor.medium);
  });

  testWidgets('취소는 왼쪽 gray, 통화는 오른쪽 medium 버튼으로 시안과 같다', (tester) async {
    await pumpDialog(tester);

    final cancel = find.widgetWithText(FillButton, '취소');
    final call = find.widgetWithText(FillButton, '통화');

    expect(tester.widget<FillButton>(cancel).type, FillButtonType.gray);
    expect(tester.widget<FillButton>(call).type, FillButtonType.medium);
    expect(tester.getTopLeft(cancel).dx, lessThan(tester.getTopLeft(call).dx));
    expect(tester.getSize(cancel).width, tester.getSize(call).width);
  });
}
