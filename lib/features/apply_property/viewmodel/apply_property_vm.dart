import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/core/router/app_router.dart';
import 'package:vine_butler/domain/property_type.dart';
import 'package:vine_butler/features/apply_property/presentation/view_state/apply_property_view_state.dart';
import 'package:vine_butler/features/property_filter/presentation/view_state/property_filter_view_state.dart';

final applyPropertyVMProvider = NotifierProvider.autoDispose<ApplyPropertyVM, ApplyPropertyViewState>(ApplyPropertyVM.new);

sealed class ApplyPropertyAction {
  const ApplyPropertyAction();

  const factory ApplyPropertyAction.navigate([String? path]) = _Navigate;
  const factory ApplyPropertyAction.transactionType(PropertyTransactionType type) = _TransactionType;
  const factory ApplyPropertyAction.propertyType(PropertyTypeFilterOption option) = _PropertyType;
  const factory ApplyPropertyAction.price(ApplyPropertyPriceField field, [double price]) = _Price;
  const factory ApplyPropertyAction.edit(ApplyPropertyPriceField? field) = _Edit;
  const factory ApplyPropertyAction.next() = _Next;
  const factory ApplyPropertyAction.confirm() = _Confirm;
}

class _Navigate extends ApplyPropertyAction {
  final String? path;

  const _Navigate([this.path]);
}

class _TransactionType extends ApplyPropertyAction {
  final PropertyTransactionType type;

  const _TransactionType(this.type);
}

class _PropertyType extends ApplyPropertyAction {
  final PropertyTypeFilterOption option;

  const _PropertyType(this.option);
}

class _Price extends ApplyPropertyAction {
  final ApplyPropertyPriceField field;
  final double price;

  const _Price(this.field, [this.price = 0]);
}

class _Edit extends ApplyPropertyAction {
  final ApplyPropertyPriceField? field;

  const _Edit(this.field);
}

class _Next extends ApplyPropertyAction {
  const _Next();
}

class _Confirm extends ApplyPropertyAction {
  const _Confirm();
}

class ApplyPropertyVM extends Notifier<ApplyPropertyViewState> {
  static const transactionTypeOptions = [
    PropertyTransactionType.rent,
    PropertyTransactionType.depositOnly,
    PropertyTransactionType.buy,
  ];

  static const propertyTypeOptions = [
    [
      PropertyTypeFilterOption.oneRoom,
      PropertyTypeFilterOption.twoRoom,
      PropertyTypeFilterOption.villa,
    ],
    [
      PropertyTypeFilterOption.apartment,
      PropertyTypeFilterOption.singleMulti,
      PropertyTypeFilterOption.commercialBuilding,
    ],
  ];

  @override
  ApplyPropertyViewState build() => ApplyPropertyViewState.initial();

  void action(ApplyPropertyAction action) {
    switch (action) {
      case _Navigate(:final path):
        _navigate(path);

      case _TransactionType(:final type):
        final selected = state.copyWith(
          transactionType: () => state.transactionType == type ? null : type,
        );

        final isEditingHiddenField = selected.editingField == ApplyPropertyPriceField.monthlyRent && !selected.isMonthlyRentVisible;

        state = isEditingHiddenField ? selected.copyWith(editingField: () => null) : selected;

      case _PropertyType(:final option):
        state = state.copyWith(
          propertyType: () => state.propertyType == option ? null : option,
        );

      case _Price(:final field, :final price):
        state = switch (field) {
          ApplyPropertyPriceField.price => state.copyWith(price: price),
          ApplyPropertyPriceField.monthlyRent => state.copyWith(monthlyRent: price),
          ApplyPropertyPriceField.maintenanceCost => state.copyWith(maintenanceCost: price),
        };

      case _Edit(:final field):
        state = state.copyWith(editingField: () => field);

      case _Next():
        state = state.copyWith(editingField: () => state.nextField);

      case _Confirm():
        if (!state.isCompleted) { return; }

        _navigate(const ApplyPropertyAddressRoute().location);
    }
  }

  void _navigate(String? path) {
    state = state.copyWith(navigateTo: () => path);
  }
}
