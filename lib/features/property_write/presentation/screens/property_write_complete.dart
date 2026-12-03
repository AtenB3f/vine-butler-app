import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/property_write/presentation/view_state/property_write_view_state.dart';
import 'package:vine_butler/features/property_write/presentation/screens/property_write_body.dart';
import 'package:vine_butler/features/property_write/presentation/screens/property_write_header.dart';
import 'package:vine_butler/features/property_write/presentation/screens/property_write_images.dart';
import 'package:vine_butler/features/property_write/presentation/screens/property_write_title.dart';
import 'package:vine_butler/features/property_write/viewmodel/property_write_vm.dart';

class PropertyWriteComplete extends ConsumerWidget {
  final PropertyWriteArgs args;

  const PropertyWriteComplete({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isImages = ref.watch(propertyWriteVMProvider(args).select((state) => state.imagePaths.isNotEmpty));
    final isGenerated = args.source == PostSource.generate;
    final titleSection = PropertyWriteTitle(args: args);
    final otherSections = [
      if (isImages) PropertyWriteImages(args: args),
      PropertyWriteBody(args: args),
    ];

    if (context.isDesktop) {
      return Align(
        alignment: Alignment.topCenter,
        child: Container(
          width: 480,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 40,
            children: [
              if (isGenerated)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [const PropertyWriteHeader(), const AppDivider(type: AppDividerType.medium), titleSection],
                )
              else
                titleSection,
              ...otherSections,
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 40,
      children: [
        if (isGenerated) ...[const PropertyWriteHeader(), const AppDivider(type: AppDividerType.medium)],
        titleSection,
        ...otherSections,
      ],
    );
  }
}
