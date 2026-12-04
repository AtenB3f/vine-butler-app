import 'package:vine_butler/features/property_list/viewmodel/property_list_vm.dart';

class FixedPropertyListVM extends PropertyListVM {
  final PropertyListViewState fixedState;

  FixedPropertyListVM(this.fixedState);

  @override
  PropertyListViewState build() => fixedState;
}
