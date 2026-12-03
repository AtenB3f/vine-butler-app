import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/core/router/app_router.dart';
import 'package:vine_butler/domain/property_type.dart';
import 'package:vine_butler/features/apply_property/presentation/view_state/apply_property_view_state.dart';
import 'package:vine_butler/features/property_filter/presentation/view_state/property_filter_view_state.dart';

final applyPropertyVMProvider = NotifierProvider.autoDispose<ApplyPropertyVM, ApplyPropertyViewState>(ApplyPropertyVM.new);

sealed class ApplyPropertyAction {
  const ApplyPropertyAction();

  const factory ApplyPropertyAction.navigate([String? path]) = _Navigate;
  const factory ApplyPropertyAction.selectTransactionType(PropertyTransactionType type) = _SelectTransactionType;
  const factory ApplyPropertyAction.selectPropertyType(PropertyTypeFilterOption option) = _SelectPropertyType;
  const factory ApplyPropertyAction.changePrice(double price) = _ChangePrice;
  const factory ApplyPropertyAction.changeMonthlyRent(double monthlyRent) = _ChangeMonthlyRent;
  const factory ApplyPropertyAction.changeMaintenanceCost(double maintenanceCost) = _ChangeMaintenanceCost;
  const factory ApplyPropertyAction.edit(ApplyPropertyPriceField? field) = _Edit;
  const factory ApplyPropertyAction.next() = _Next;
  const factory ApplyPropertyAction.confirm() = _Confirm;
}

class _Navigate extends ApplyPropertyAction {
  final String? path;

  const _Navigate([this.path]);
}

class _SelectTransactionType extends ApplyPropertyAction {
  final PropertyTransactionType type;

  const _SelectTransactionType(this.type);
}

class _SelectPropertyType extends ApplyPropertyAction {
  final PropertyTypeFilterOption option;

  const _SelectPropertyType(this.option);
}

class _ChangePrice extends ApplyPropertyAction {
  final double price;

  const _ChangePrice(this.price);
}

class _ChangeMonthlyRent extends ApplyPropertyAction {
  final double monthlyRent;

  const _ChangeMonthlyRent(this.monthlyRent);
}

class _ChangeMaintenanceCost extends ApplyPropertyAction {
  final double maintenanceCost;

  const _ChangeMaintenanceCost(this.maintenanceCost);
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

      case _SelectTransactionType(:final type):
        final selected = state.copyWith(
          transactionType: () => state.transactionType == type ? null : type,
        );

        final isEditingHiddenField = selected.editingField == ApplyPropertyPriceField.monthlyRent && !selected.isMonthlyRentVisible;

        state = isEditingHiddenField ? selected.copyWith(editingField: () => null) : selected;

      case _SelectPropertyType(:final option):
        state = state.copyWith(
          propertyType: () => state.propertyType == option ? null : option,
        );

      case _ChangePrice(:final price):
        state = state.copyWith(price: price);

      case _ChangeMonthlyRent(:final monthlyRent):
        state = state.copyWith(monthlyRent: monthlyRent);

      case _ChangeMaintenanceCost(:final maintenanceCost):
        state = state.copyWith(maintenanceCost: maintenanceCost);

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
