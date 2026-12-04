import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/core/router/app_router.dart';
import 'package:vine_butler/domain/property_type.dart';
import 'package:vine_butler/features/find_property/presentation/view_state/find_property_view_state.dart';
import 'package:vine_butler/features/property_filter/presentation/view_state/property_filter_view_state.dart';
import 'package:vine_butler/features/property_list/viewmodel/property_list_vm.dart';

final findPropertyVMProvider = NotifierProvider<FindPropertyVM, FindPropertyViewState>(FindPropertyVM.new);

sealed class FindPropertyAction {
  const FindPropertyAction();

  const factory FindPropertyAction.navigate([String? path]) = _Navigate;
  const factory FindPropertyAction.transactionType(PropertyTransactionType type) = _TransactionType;
  const factory FindPropertyAction.propertyType(PropertyTypeFilterOption option) = _PropertyType;
  const factory FindPropertyAction.price(FindPropertyPriceField field, [double price]) = _Price;
  const factory FindPropertyAction.edit(FindPropertyPriceField? field) = _Edit;
  const factory FindPropertyAction.next() = _Next;
  const factory FindPropertyAction.confirm() = _Confirm;
}

class _Navigate extends FindPropertyAction {
  final String? path;

  const _Navigate([this.path]);
}

class _TransactionType extends FindPropertyAction {
  final PropertyTransactionType type;

  const _TransactionType(this.type);
}

class _PropertyType extends FindPropertyAction {
  final PropertyTypeFilterOption option;

  const _PropertyType(this.option);
}

class _Price extends FindPropertyAction {
  final FindPropertyPriceField field;
  final double price;

  const _Price(this.field, [this.price = 0]);
}

class _Edit extends FindPropertyAction {
  final FindPropertyPriceField? field;

  const _Edit(this.field);
}

class _Next extends FindPropertyAction {
  const _Next();
}

class _Confirm extends FindPropertyAction {
  const _Confirm();
}

class FindPropertyVM extends Notifier<FindPropertyViewState> {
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
  FindPropertyViewState build() => FindPropertyViewState.initial();

  void action(FindPropertyAction action) {
    switch (action) {
      case _Navigate(:final path):
        _navigate(path);

      case _TransactionType(:final type):
        state = state.copyWith(
          transactionType: () => state.transactionType == type ? null : type,
        );

      case _PropertyType(:final option):
        final isSelected = state.propertyTypes.containsAll(option.types);

        state = state.copyWith(
          propertyTypes: isSelected
              ? state.propertyTypes.difference(option.types)
              : state.propertyTypes.union(option.types),
        );

      case _Price(:final field, :final price):
        state = switch (field) {
          FindPropertyPriceField.price => state.copyWith(price: price),
        };

      case _Edit(:final field):
        state = state.copyWith(editingField: () => field);

      case _Next():
        state = state.copyWith(editingField: () => null);

      case _Confirm():
        final filter = PropertyFilterData(
          transactionType: state.transactionType,
          propertyTypes: state.propertyTypes,
          price: state.price,
        );

        ref.read(propertyListVMProvider.notifier)
          ..action(const PropertyListAction.search(''))
          ..action(const PropertyListAction.togglePanel(false))
          ..action(PropertyListAction.filter(filter));
        state = FindPropertyViewState.initial();
        _navigate(const PropertyListRoute().location);
    }
  }

  void _navigate(String? path) {
    state = state.copyWith(navigateTo: () => path);
  }
}
