import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/property_write/viewmodel/property_write_vm.dart';

class PropertyWriteImages extends ConsumerWidget {
  final PropertyWriteArgs args;

  const PropertyWriteImages({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imagePaths = ref.watch(propertyWriteVMProvider(args).select((state) => state.imagePaths));
    final viewModel = ref.read(propertyWriteVMProvider(args).notifier);
    final slider = SizedBox(
      height: context.isDesktop ? 246 : 214,
      child: AppImagePage(
        viewState: AppImagePageViewState(images: [for (final path in imagePaths) FileImage(File(path))]),
        onTap: (index) => viewModel.action(PropertyWriteAction.copyImage(index)),
      ),
    );

    if (!context.isDesktop) { return slider; }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        _grayTagButton('사진 복사', () => viewModel.action(const PropertyWriteAction.copyImage(null))),
        slider,
      ],
    );
  }

  Widget _grayTagButton(String text, VoidCallback onTap) {
    return Pressable(
      onTap: onTap,
      child: GrayTag(text: text, size: GrayTagSize.medium),
    );
  }
}
