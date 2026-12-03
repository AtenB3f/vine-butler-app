import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/extra/viewmodel/apply_property_extra_vm.dart';

class ApplyPropertyExtraFurniture extends ConsumerWidget {
  const ApplyPropertyExtraFurniture({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final furnitureOptions = ref.watch(applyPropertyExtraVMProvider.select((state) => state.furnitureOptions));
    final viewModel = ref.read(applyPropertyExtraVMProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        AppFontStyle.bold1.text('가구 옵션', TextColor.medium),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 8,
            runSpacing: 10,
            children: [
              for (final option in ApplyPropertyExtraVM.furnitureOptions)
                _chip(
                  text: option,
                  isSelected: furnitureOptions.contains(option),
                  onTap: () => viewModel.action(ApplyPropertyExtraAction.toggleFurniture(option)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chip({required String text, required bool isSelected, required VoidCallback onTap}) {
    return IntrinsicWidth(
      child: OutlineButton(
        type: isSelected ? OutlineButtonType.main : OutlineButtonType.gray,
        size: BoxButtonSize.medium,
        text: text,
        onTap: onTap,
      ),
    );
  }
}
