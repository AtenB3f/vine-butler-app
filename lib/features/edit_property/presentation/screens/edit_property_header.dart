import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/core/router/app_router.dart';
import 'package:vine_butler/features/edit_property/edit_property_vm.dart';
import 'package:vine_butler/features/edit_property/presentation/screens/edit_property_images.dart';

class EditPropertyHeader extends ConsumerWidget {
  final String id;

  const EditPropertyHeader({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(editPropertyVMProvider(id));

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
        EditPropertyImages(id: id),
      ],
    );
  }
}
