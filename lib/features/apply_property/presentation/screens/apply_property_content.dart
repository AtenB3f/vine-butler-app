import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/apply_property_type_vm.dart';
import 'package:vine_butler/features/apply_property/presentation/apply_property_type_view_state.dart';
import 'package:vine_butler/features/apply_property/presentation/screens/apply_property_building_type.dart';
import 'package:vine_butler/features/apply_property/presentation/screens/apply_property_price.dart';
import 'package:vine_butler/features/apply_property/presentation/screens/apply_property_transaction.dart';

class ApplyPropertyContent extends ConsumerStatefulWidget {
  final ValueChanged<GlobalKey?> onFocusedKeyChange;

  const ApplyPropertyContent({super.key, required this.onFocusedKeyChange});

  static PriceKeypad? keypad(ApplyPropertyTypeViewState state, ApplyPropertyTypeVM viewModel) {
    final field = state.editingField;

    if (field == null) { return null; }

    final amount = switch (field) {
      ApplyPropertyPriceField.price => state.price,
      ApplyPropertyPriceField.monthlyRent => state.monthlyRent,
      ApplyPropertyPriceField.maintenanceCost => state.maintenanceCost,
    };

    return PriceKeypad(
      key: ValueKey(field),
      viewState: PriceKeypadViewState(value: amount.toInt()),
      onChanged: (value) => viewModel.action(switch (field) {
        ApplyPropertyPriceField.price => ApplyPropertyTypeAction.changePrice(value.toDouble()),
        ApplyPropertyPriceField.monthlyRent => ApplyPropertyTypeAction.changeMonthlyRent(value.toDouble()),
        ApplyPropertyPriceField.maintenanceCost => ApplyPropertyTypeAction.changeMaintenanceCost(value.toDouble()),
      }),
      onConfirm: () => viewModel.action(const ApplyPropertyTypeAction.next()),
    );
  }

  @override
  ConsumerState<ApplyPropertyContent> createState() => _ApplyPropertyContentState();
}

class _ApplyPropertyContentState extends ConsumerState<ApplyPropertyContent> {
  final Map<ApplyPropertyPriceField, FocusNode> _focusNodes = {
    for (final field in ApplyPropertyPriceField.values) field: FocusNode(),
  };
  final Map<ApplyPropertyPriceField, GlobalKey> _fieldKeys = {
    for (final field in ApplyPropertyPriceField.values) field: GlobalKey(),
  };

  ApplyPropertyTypeVM get _viewModel => ref.read(applyPropertyTypeVMProvider.notifier);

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

  void _onFocus(ApplyPropertyPriceField field, bool isFocus) {
    if (isFocus) {
      widget.onFocusedKeyChange(_fieldKeys[field]);
      _viewModel.action(ApplyPropertyTypeAction.edit(field));
      return;
    }
    if (_focusNodes.values.any((node) => node.hasFocus)) { return; }

    widget.onFocusedKeyChange(null);
    _viewModel.action(const ApplyPropertyTypeAction.edit(null));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(applyPropertyTypeVMProvider.select((state) => state.editingField), (_, field) {
      for (final MapEntry(key: nodeField, value: node) in _focusNodes.entries) {
        if (nodeField == field && !node.hasFocus) { node.requestFocus(); }
        if (field == null && node.hasFocus) { node.unfocus(); }
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 40,
      children: [
        const ApplyPropertyTransaction(),
        const ApplyPropertyBuildingType(),
        ApplyPropertyPrice(focusNodes: _focusNodes, fieldKeys: _fieldKeys),
      ],
    );
  }
}
