import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/features/apply_property/address/viewmodel/apply_property_address_vm.dart';
import 'package:vine_butler/features/apply_property/address/presentation/screens/apply_property_address_detail.dart';
import 'package:vine_butler/features/apply_property/address/presentation/screens/apply_property_address_input.dart';

class ApplyPropertyAddressContent extends ConsumerWidget {
  final ValueChanged<GlobalKey?> onFocusedKeyChange;

  const ApplyPropertyAddressContent({super.key, required this.onFocusedKeyChange});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMapVisible = ref.watch(applyPropertyAddressVMProvider.select((state) => state.isMapVisible));

    if (isMapVisible) { return ApplyPropertyAddressDetail(onFocusedKeyChange: onFocusedKeyChange); }

    return const ApplyPropertyAddressInput();
  }
}
