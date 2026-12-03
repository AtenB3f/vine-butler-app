import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/core/router/app_router.dart';
import 'package:vine_butler/features/edit_property/basic/viewmodel/edit_property_basic_vm.dart';
import 'package:vine_butler/features/edit_property/basic/presentation/screens/edit_property_basic_images.dart';

class EditPropertyBasicHeader extends ConsumerWidget {
  final String id;

  const EditPropertyBasicHeader({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(editPropertyBasicVMProvider(id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Pressable(
          onTap: () => EditPropertyAddressRoute(id: id).push(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  Flexible(child: AppFontStyle.header1.text(state.unitAddress, TextColor.dark)),
                  AppIcons.editLG(TextColor.dark),
                ],
              ),
              AppFontStyle.sub1.text(state.regionAddress, TextColor.dark),
            ],
          ),
        ),
        EditPropertyBasicImages(id: id),
      ],
    );
  }
}
