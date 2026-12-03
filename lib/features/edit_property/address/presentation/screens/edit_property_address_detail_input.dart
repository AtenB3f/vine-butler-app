import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/edit_property/address/viewmodel/edit_property_address_vm.dart';

class EditPropertyAddressDetailInput extends ConsumerWidget {
  final String id;
  final Widget detailField;

  const EditPropertyAddressDetailInput({super.key, required this.id, required this.detailField});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(editPropertyAddressVMProvider(id).notifier);

    return Column(
      spacing: 10,
      children: [
        detailField,
        FillButton(
          type: FillButtonType.gray,
          size: BoxButtonSize.large,
          text: '주소 재설정',
          onTap: () => viewModel.action(const EditPropertyAddressAction.resetAddress()),
        ),
      ],
    );
  }
}
