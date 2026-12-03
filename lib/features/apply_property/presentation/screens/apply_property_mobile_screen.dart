import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/viewmodel/apply_property_vm.dart';
import 'package:vine_butler/features/apply_property/presentation/view_state/apply_property_view_state.dart';
import 'package:vine_butler/features/apply_property/presentation/screens/apply_property_content.dart';
import 'package:vine_butler/features/apply_property/presentation/screens/apply_property_mobile_content.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class ApplyPropertyMobileScreen extends ConsumerStatefulWidget {
  const ApplyPropertyMobileScreen({super.key});

  @override
  ConsumerState<ApplyPropertyMobileScreen> createState() => _ApplyPropertyMobileScreenState();
}

class _ApplyPropertyMobileScreenState extends ConsumerState<ApplyPropertyMobileScreen> {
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

    return AppScaffold(
      title: '매물 등록',
      leftIcon: AppIcons.chevronLeftMD,
      onLeftTap: () => context.pop(),
      body: Column(
        children: [
          Expanded(
            child: AppKeyboardScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
              focusedKey: _focusedKey,
              child: ApplyPropertyMobileContent(onFocusedKeyChange: (key) => setState(() => _focusedKey = key)),
            ),
          ),
          PriceKeypad.animated(
            keypad: ApplyPropertyContent.keypad(state, viewModel),
            placeholder: _nextButton(state, viewModel),
          ),
        ],
      ),
    );
  }

  Widget _nextButton(ApplyPropertyViewState state, ApplyPropertyVM viewModel) {
    return Container(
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
    );
  }
}
