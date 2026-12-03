import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/components.dart';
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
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
                  Padding(
                    padding: const EdgeInsets.only(left: 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: PriceKeypad.animated(keypad: ApplyPropertyContent.keypad(state, viewModel)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
