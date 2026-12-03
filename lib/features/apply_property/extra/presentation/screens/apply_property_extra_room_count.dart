import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/extra/viewmodel/apply_property_extra_vm.dart';

class ApplyPropertyExtraRoomCount extends ConsumerWidget {
  const ApplyPropertyExtraRoomCount({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomCount = ref.watch(applyPropertyExtraVMProvider.select((state) => state.roomCount));
    final viewModel = ref.read(applyPropertyExtraVMProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        AppFontStyle.bold1.text('방 개수', TextColor.medium),
        SizedBox(
          width: double.infinity,
          child: Row(
            spacing: 8,
            children: [
              for (final count in ApplyPropertyExtraVM.roomCountOptions)
                _chip(
                  text: '$count개',
                  isSelected: roomCount == count,
                  onTap: () => viewModel.action(ApplyPropertyExtraAction.selectRoomCount(count)),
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
