import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/presentation/view_state/apply_property_view_state.dart';
import 'package:vine_butler/features/apply_property/viewmodel/apply_property_vm.dart';
import 'package:vine_butler/features/apply_property/presentation/screens/apply_property_content.dart';
import 'package:vine_butler/features/apply_property/presentation/screens/apply_property_desktop_content.dart';
import 'package:vine_butler/features/apply_property/presentation/screens/apply_property_desktop_title.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class ApplyPropertyDesktopScreen extends ConsumerStatefulWidget {
  const ApplyPropertyDesktopScreen({super.key});

  @override
  ConsumerState<ApplyPropertyDesktopScreen> createState() => _ApplyPropertyDesktopScreenState();
}

class _ApplyPropertyDesktopScreenState extends ConsumerState<ApplyPropertyDesktopScreen> {
  GlobalKey? _focusedKey;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(applyPropertyVMProvider);
    final viewModel = ref.read(applyPropertyVMProvider.notifier);

    ref.handleEvent(
      applyPropertyVMProvider.select((state) => state.navigateTo),
      consume: () => viewModel.action(const ApplyPropertyAction.navigate()),
      onEvent: (location) => context.push(location),
    );

    return ColoredBox(
      color: StateColor.white,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ApplyPropertyDesktopTitle(),
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: AppKeyboardScrollView(
                        padding: const EdgeInsets.all(40),
                        focusedKey: _focusedKey,
                        child: ApplyPropertyDesktopContent(onFocusedKeyChange: (key) => setState(() => _focusedKey = key)),
                      ),
                    ),
                    _nextButton(state, viewModel),
                    PriceKeypad.animated(keypad: ApplyPropertyContent.keypad(state, viewModel)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _nextButton(ApplyPropertyViewState state, ApplyPropertyVM viewModel) {
    return AppOverflowClip(
      sides: const [AppClipSide.top],
      overflow: AppShadow.top.blurRadius * 2,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        decoration: const BoxDecoration(
          color: StateColor.white,
          boxShadow: [AppShadow.top],
        ),
        child: FillButton(
          type: state.isCompleted ? FillButtonType.medium : FillButtonType.gray,
          size: BoxButtonSize.large,
          text: '다음',
          onTap: () => viewModel.action(const ApplyPropertyAction.confirm()),
        ),
      ),
    );
  }
}
