import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/viewmodel/apply_property_vm.dart';
import 'package:vine_butler/features/apply_property/presentation/screens/apply_property_content.dart';

class ApplyPropertyDesktopContent extends ConsumerWidget {
  final ValueChanged<GlobalKey?> onFocusedKeyChange;

  const ApplyPropertyDesktopContent({super.key, required this.onFocusedKeyChange});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCompleted = ref.watch(applyPropertyVMProvider.select((state) => state.isCompleted));
    final viewModel = ref.read(applyPropertyVMProvider.notifier);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 40,
        children: [
          ApplyPropertyContent(onFocusedKeyChange: onFocusedKeyChange),
          FillButton(
            type: isCompleted ? FillButtonType.medium : FillButtonType.gray,
            size: BoxButtonSize.large,
            text: '다음',
            onTap: () => viewModel.action(const ApplyPropertyAction.confirm()),
          ),
        ],
      ),
    );
  }
}
