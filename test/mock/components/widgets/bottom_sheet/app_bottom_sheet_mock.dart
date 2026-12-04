import 'package:vine_butler/components/components.dart';

const mockAppBottomSheetDetailMenu = AppBottomSheetViewState(
  items: [
    AppSheetItemViewState(text: '수정', image: AppIcons.editMD),
    AppSheetItemViewState(text: '삭제', image: AppIcons.trashMD),
  ],
  selectedIndex: -1,
);

const mockAppBottomSheetBottomInsets = <String, double>{
  'no_inset': 0,
  'android_nav_bar': 48,
  'ios_home_indicator': 34,
};
