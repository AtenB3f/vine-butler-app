import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/features/property_list/presentation/screens/property_list_screen.dart';
import 'package:vine_butler/features/property_list/viewmodel/property_list_vm.dart';

import '../../../../helpers/fakes/fixed_property_list_vm.dart';
import '../../../../helpers/golden.dart';
import '../../../../helpers/screenshot.dart';
import '../../../../mock/mock.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final MapEntry(key: name, value: viewState) in mockPropertyListStates.entries) {
    for (final (suffix, size) in [('', mobileSize), ('_desktop', desktopSize)]) {
      testWidgets('$name$suffix', (tester) async {
        await pumpGolden(
          tester,
          screenshotFrame(const Scaffold(backgroundColor: Colors.white, body: PropertyListScreen())),
          overrides: [propertyListVMProvider.overrideWith(() => FixedPropertyListVM(viewState))],
          size: size,
        );

        await saveScreenshot(tester, 'property_list/$name$suffix.png');
      });
    }
  }
}
