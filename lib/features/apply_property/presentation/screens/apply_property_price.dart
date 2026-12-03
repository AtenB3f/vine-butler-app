import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/viewmodel/apply_property_vm.dart';
import 'package:vine_butler/features/apply_property/presentation/view_state/apply_property_view_state.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class ApplyPropertyPrice extends ConsumerWidget {
  final Map<ApplyPropertyPriceField, FocusNode> focusNodes;
  final Map<ApplyPropertyPriceField, GlobalKey> fieldKeys;

  const ApplyPropertyPrice({super.key, required this.focusNodes, required this.fieldKeys});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(applyPropertyVMProvider);
    final viewModel = ref.read(applyPropertyVMProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 20,
      children: [
        _amountField(
          state: state,
          field: ApplyPropertyPriceField.price,
          title: state.priceLabel,
          amount: state.price,
          onClear: () => viewModel.action(const ApplyPropertyAction.changePrice(0)),
        ),
        if (state.isMonthlyRentVisible)
          _amountField(
            state: state,
            field: ApplyPropertyPriceField.monthlyRent,
            title: '월세',
            amount: state.monthlyRent,
            onClear: () => viewModel.action(const ApplyPropertyAction.changeMonthlyRent(0)),
          ),
        _amountField(
          state: state,
          field: ApplyPropertyPriceField.maintenanceCost,
          title: '관리비',
          amount: state.maintenanceCost,
          zeroText: '관리비 없음',
          onClear: () => viewModel.action(const ApplyPropertyAction.changeMaintenanceCost(0)),
        ),
      ],
    );
  }

  Widget _amountField({
    required ApplyPropertyViewState state,
    required ApplyPropertyPriceField field,
    required String title,
    required double amount,
    required VoidCallback onClear,
    String? zeroText,
  }) {
    final focusNode = focusNodes[field]!;

    return Column(
      key: fieldKeys[field],
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        AppFontStyle.bold1.text(title, TextColor.medium),
        Focus(
          focusNode: focusNode,
          child: PriceField(
            viewState: PriceFieldViewState(
              text: amount == 0 ? zeroText ?? amount.formattedKRW : amount.formattedKRW,
              subText: amount == 0 ? null : '${amount.formattedNumber}원',
              isFocused: state.editingField == field,
            ),
            onTap: focusNode.requestFocus,
            onClear: onClear,
          ),
        ),
      ],
    );
  }
}
