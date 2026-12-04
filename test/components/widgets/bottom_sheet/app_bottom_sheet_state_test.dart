import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/components/components.dart';

import '../../../helpers/golden.dart';
import '../../../helpers/screenshot.dart';
import '../../../mock/mock.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final MapEntry(key: name, value: inset) in mockAppBottomSheetBottomInsets.entries) {
    testWidgets(name, (tester) async {
      tester.view.physicalSize = mobileSize;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(fontFamily: 'Pretendard'),
          builder: (context, child) => screenshotFrame(
            MediaQuery(
              data: MediaQuery.of(context).copyWith(viewPadding: EdgeInsets.only(bottom: inset), padding: EdgeInsets.only(bottom: inset)),
              child: child!,
            ),
          ),
          home: Builder(
            builder: (context) => Scaffold(
              backgroundColor: Colors.white,
              body: Center(child: TextButton(onPressed: () => showAppBottomSheet(context, mockAppBottomSheetDetailMenu), child: const Text('open'))),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await settleGolden(tester);

      await saveScreenshot(tester, 'components/app_bottom_sheet/$name.png');
    });
  }
}
