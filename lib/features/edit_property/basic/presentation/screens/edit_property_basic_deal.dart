import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/domain/property_type.dart';
import 'package:vine_butler/features/edit_property/basic/viewmodel/edit_property_basic_vm.dart';
import 'package:vine_butler/features/edit_property/basic/presentation/view_state/edit_property_basic_view_state.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class EditPropertyBasicDeal extends ConsumerStatefulWidget {
  final String id;
  final void Function(GlobalKey key, bool isFocus) onFocus;

  const EditPropertyBasicDeal({super.key, required this.id, required this.onFocus});

  @override
  ConsumerState<EditPropertyBasicDeal> createState() => _EditPropertyBasicDealState();
}

class _EditPropertyBasicDealState extends ConsumerState<EditPropertyBasicDeal> {
  final Map<EditPropertyPriceField, FocusNode> _focusNodes = {
    for (final field in EditPropertyPriceField.values) field: FocusNode(),
  };
  final Map<EditPropertyPriceField, GlobalKey> _fieldKeys = {
    for (final field in EditPropertyPriceField.values) field: GlobalKey(),
  };

  EditPropertyBasicVM get _viewModel => ref.read(editPropertyBasicVMProvider(widget.id).notifier);

  @override
  void initState() {
    super.initState();

    for (final MapEntry(key: field, value: node) in _focusNodes.entries) {
      node.addListener(() => _onFocus(field, node.hasFocus));
    }
  }

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _onFocus(EditPropertyPriceField field, bool isFocus) {
    widget.onFocus(_fieldKeys[field]!, isFocus);

    if (isFocus) { return _viewModel.action(EditPropertyBasicAction.edit(field)); }
    if (_focusNodes.values.any((node) => node.hasFocus)) { return; }

    _viewModel.action(const EditPropertyBasicAction.edit(null));
  }

  @override
  Widget build(BuildContext context) {
    final provider = editPropertyBasicVMProvider(widget.id);
    final state = ref.watch(provider);

    ref.listen(provider.select((state) => state.editingField), (_, field) {
      for (final MapEntry(key: nodeField, value: node) in _focusNodes.entries) {
        if (nodeField == field && !node.hasFocus) { node.requestFocus(); }
        if (field == null && node.hasFocus) { node.unfocus(); }
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 40,
      children: [
        _group('거래 유형', _transaction(state)),
        _prices(state),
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

  Widget _transaction(EditPropertyBasicViewState state) {
    return Row(
      spacing: 6,
      children: [
        for (final type in const [PropertyTransactionType.buy, PropertyTransactionType.depositOnly, PropertyTransactionType.rent])
          Expanded(
            child: OutlineButton(
              type: state.transactionType == type ? type.buttonType : OutlineButtonType.gray,
              size: BoxButtonSize.large,
              text: type.label,
              onTap: () => _viewModel.action(EditPropertyBasicAction.transactionType(type)),
            ),
          ),
      ],
    );
  }

  Widget _prices(EditPropertyBasicViewState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 20,
      children: [
        _amountField(
          state: state,
          field: EditPropertyPriceField.price,
          title: state.priceLabel,
        ),
        if (state.isMonthlyRentVisible)
          _amountField(
            state: state,
            field: EditPropertyPriceField.monthlyRent,
            title: '월세',
          ),
        _amountField(
          state: state,
          field: EditPropertyPriceField.maintenanceCost,
          title: '관리비',
          zeroText: '관리비 없음',
        ),
      ],
    );
  }

  Widget _amountField({
    required EditPropertyBasicViewState state,
    required EditPropertyPriceField field,
    required String title,
    String? zeroText,
  }) {
    final focusNode = _focusNodes[field]!;
    final amount = state.amount(field);

    return Column(
      key: _fieldKeys[field],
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
            onClear: () => _viewModel.action(EditPropertyBasicAction.price(field)),
          ),
        ),
      ],
    );
  }
}
