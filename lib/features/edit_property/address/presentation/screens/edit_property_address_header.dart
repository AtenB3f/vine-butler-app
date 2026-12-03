import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/edit_property/address/viewmodel/edit_property_address_vm.dart';

class EditPropertyAddressHeader extends ConsumerWidget {
  final String id;

  const EditPropertyAddressHeader({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(editPropertyAddressVMProvider(id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        AppFontStyle.header1.text(state.unitAddress, TextColor.dark),
        AppFontStyle.sub1.text(state.regionAddress, TextColor.dark),
      ],
    );
  }
}
