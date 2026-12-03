import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/property_write/presentation/view_state/property_write_view_state.dart';
import 'package:vine_butler/features/property_write/viewmodel/property_write_vm.dart';

class PropertyWriteTitle extends ConsumerWidget {
  final PropertyWriteArgs args;

  const PropertyWriteTitle({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = ref.watch(propertyWriteVMProvider(args).select((state) => state.title));
    final viewModel = ref.read(propertyWriteVMProvider(args).notifier);

    return _section(
      label: '제목',
      copyText: '제목 복사',
      onCopy: () => viewModel.action(const PropertyWriteAction.copy(PostContentType.title)),
      children: [AppFontStyle.sub3.text(title, TextColor.dark)],
    );
  }

  Widget _section({
    required String label,
    required String copyText,
    required VoidCallback onCopy,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Row(
          children: [
            Expanded(child: AppFontStyle.bold1.text(label, TextColor.medium)),
            _grayTagButton(copyText, onCopy),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: children,
        ),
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
