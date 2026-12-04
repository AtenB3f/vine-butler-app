import 'package:vine_butler/domain/property_type.dart';
import 'package:vine_butler/features/property_filter/presentation/view_state/property_filter_view_state.dart';
import 'package:vine_butler/features/property_list/presentation/view_state/property_list_item_view_state.dart';
import 'package:vine_butler/features/property_list/viewmodel/property_list_vm.dart';

final mockPropertyListItemRent = PropertyListItemViewState(
  id: 'rent',
  amount: 50000000,
  monthlyAmount: 500000,
  address: '정자동 178-1 202호',
  transactionType: PropertyTransactionType.rent,
  propertyType: PropertyType.villa,
  tag: const ['방 2개', '주차가능'],
);

final mockPropertyListItemDepositOnly = PropertyListItemViewState(
  id: 'deposit-only',
  amount: 120006000,
  address: '역삼동 1-1 1501호',
  transactionType: PropertyTransactionType.depositOnly,
  propertyType: PropertyType.apartment,
  tag: const ['방 3개', '보증보험가입'],
);

final mockPropertyListItemBuy = PropertyListItemViewState(
  id: 'buy',
  amount: 1234560000,
  address: '서초동 1303-34',
  transactionType: PropertyTransactionType.buy,
  propertyType: PropertyType.commercialBuilding,
  tag: const [],
);

final mockPropertyListItems = PropertyListViewState(
  items: [mockPropertyListItemRent, mockPropertyListItemDepositOnly, mockPropertyListItemBuy],
);

const mockPropertyListEmpty = PropertyListViewState(items: []);

const mockPropertyListSearchEmpty = PropertyListViewState(
  items: [],
  query: '정자동',
  filter: PropertyFilterData(transactionType: PropertyTransactionType.rent),
);

final mockPropertyListStates = <String, PropertyListViewState>{
  'items': mockPropertyListItems,
  'empty': mockPropertyListEmpty,
  'search_empty': mockPropertyListSearchEmpty,
};
