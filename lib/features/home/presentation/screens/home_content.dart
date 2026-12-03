import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/home/viewmodel/home_vm.dart';

class HomeContent extends ConsumerWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = context.isMobile;
    final buttonSize = isMobile ? const Size(240, 120) : const Size(160, 80);
    final buttonSpacing = isMobile ? 0.0 : 10.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 40,
      children: [
        AppFontStyle.header1.text('어떻게 찾아 오셨나요?', TextColor.dark),
        ImageButton(
          image: 'Property_Find',
          size: buttonSize,
          alignment: ContentAlignment.top,
          spacing: buttonSpacing,
          font: AppFontStyle.sub3,
          fontColor: TextColor.dark,
          text: '찾아요',
          onTap: () => ref.read(homeVMProvider.notifier).action(const HomeAction.find()),
        ),
        ImageButton(
          image: 'Property_Apply',
          size: buttonSize,
          alignment: ContentAlignment.top,
          spacing: buttonSpacing,
          font: AppFontStyle.sub3,
          fontColor: TextColor.dark,
          text: '맡겨요',
          onTap: () => ref.read(homeVMProvider.notifier).action(const HomeAction.apply()),
        ),
      ],
    );
  }
}
