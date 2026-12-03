import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/extra/viewmodel/apply_property_extra_vm.dart';

class ApplyPropertyExtraOptions extends ConsumerWidget {
  const ApplyPropertyExtraOptions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(applyPropertyExtraVMProvider);
    final viewModel = ref.read(applyPropertyExtraVMProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        _group(
          '전세보증보험',
          _binaryButtons(
            trueText: '가입 가능',
            falseText: '가입 불가능',
            value: state.isAvailableSuretyInsurance,
            onSelect: (value) => viewModel.action(ApplyPropertyExtraAction.selectSuretyInsurance(value)),
          ),
        ),
        _group(
          '융자',
          _binaryButtons(
            trueText: '융자 있음',
            falseText: '융자 없음',
            value: state.hasLoan,
            onSelect: (value) => viewModel.action(ApplyPropertyExtraAction.selectLoan(value)),
          ),
        ),
        _group(
          '주차',
          _binaryButtons(
            trueText: '주차 가능',
            falseText: '주차 불가능',
            value: state.isAvailableParking,
            onSelect: (value) => viewModel.action(ApplyPropertyExtraAction.selectParking(value)),
          ),
        ),
      ],
    );
  }

  Widget _group(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        AppFontStyle.bold1.text(title, TextColor.medium),
        SizedBox(width: double.infinity, child: child),
      ],
    );
  }

  Widget _binaryButtons({
    required String trueText,
    required String falseText,
    required bool? value,
    required ValueChanged<bool> onSelect,
  }) {
    return Row(
      spacing: 6,
      children: [
        Expanded(
          child: FillButton(
            type: value == true ? FillButtonType.medium : FillButtonType.gray,
            size: BoxButtonSize.small,
            text: trueText,
            onTap: () => onSelect(true),
          ),
        ),
        Expanded(
          child: FillButton(
            type: value == false ? FillButtonType.medium : FillButtonType.gray,
            size: BoxButtonSize.small,
            text: falseText,
            onTap: () => onSelect(false),
          ),
        ),
      ],
    );
  }
}
