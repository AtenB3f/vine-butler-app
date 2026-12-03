import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/property_write/presentation/view_state/property_write_view_state.dart';
import 'package:vine_butler/features/property_write/viewmodel/property_write_vm.dart';

class PropertyWriteBody extends ConsumerWidget {
  final PropertyWriteArgs args;

  const PropertyWriteBody({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = ref.watch(propertyWriteVMProvider(args).select((state) => state.body));
    final viewModel = ref.read(propertyWriteVMProvider(args).notifier);

    return _section(
      label: '본문',
      copyText: '본문 복사',
      onCopy: () => viewModel.action(const PropertyWriteAction.copy(PostContentType.body)),
      children: [MarkdownBody(data: body, styleSheet: _markdownStyle())],
    );
  }

  MarkdownStyleSheet _markdownStyle() {
    return MarkdownStyleSheet(
      p: AppFontStyle.body2.style(TextColor.dark),
      h1: AppFontStyle.header2.style(TextColor.dark),
      h2: AppFontStyle.header3.style(TextColor.dark),
      h3: AppFontStyle.bold3.style(TextColor.dark),
      strong: const TextStyle(fontWeight: FontWeight.w700),
      listBullet: AppFontStyle.body2.style(TextColor.dark),
      blockSpacing: 10,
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
