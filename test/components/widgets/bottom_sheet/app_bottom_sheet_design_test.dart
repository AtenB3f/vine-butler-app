import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/components/components.dart';

import '../../../helpers/golden.dart';
import '../../../mock/mock.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final MapEntry(key: name, value: inset) in mockAppBottomSheetBottomInsets.entries) {
    testWidgets('$name: 목록 아래 여백 40 밑에 하단 safe area(${inset.toInt()}) 영역이 있다', (tester) async {
      tester.view.physicalSize = mobileSize;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Pretendard'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(viewPadding: EdgeInsets.only(bottom: inset), padding: EdgeInsets.only(bottom: inset)),
            child: child!,
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(child: TextButton(onPressed: () => showAppBottomSheet(context, mockAppBottomSheetDetailMenu), child: const Text('open'))),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await settleGolden(tester);

      final sheetBottom = tester.getBottomLeft(find.byType(AppBottomSheet)).dy;
      final lastItemBottom = tester.getBottomLeft(find.ancestor(of: find.text('삭제'), matching: find.byType(Pressable))).dy;

      final listBottom = tester.getBottomLeft(find.byType(ListView)).dy;

      expect(sheetBottom, mobileSize.height);
      expect(listBottom - lastItemBottom, 40);
      expect(sheetBottom - listBottom, inset);
    });
  }
}
