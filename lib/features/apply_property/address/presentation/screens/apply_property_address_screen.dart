import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/address/viewmodel/apply_property_address_vm.dart';
import 'package:vine_butler/features/apply_property/address/presentation/view_state/apply_property_address_view_state.dart';
import 'package:vine_butler/features/apply_property/address/presentation/screens/apply_property_address_content.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class ApplyPropertyAddressScreen extends ConsumerStatefulWidget {
  const ApplyPropertyAddressScreen({super.key});

  @override
  ConsumerState<ApplyPropertyAddressScreen> createState() => _ApplyPropertyAddressScreenState();
}

class _ApplyPropertyAddressScreenState extends ConsumerState<ApplyPropertyAddressScreen> {
  GlobalKey? _focusedKey;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(applyPropertyAddressVMProvider);
    final viewModel = ref.read(applyPropertyAddressVMProvider.notifier);

    // 네비게이션
    ref.handleEvent(
      applyPropertyAddressVMProvider.select((state) => state.navigateTo),
      consume: () => viewModel.action(const ApplyPropertyAddressAction.navigate()),
      onEvent: (location) => context.push(location),
    );

    // 에러 토스트
    ref.handleEvent(
      applyPropertyAddressVMProvider.select((state) => state.errorMessage),
      consume: () => viewModel.action(const ApplyPropertyAddressAction.clearError()),
      onEvent: (message) => showAppToast(
        context,
        AppToastViewState(type: AppToastType.warning, text: message, hasLink: false),
      ),
    );

    ref.listen(applyPropertyAddressVMProvider.select((state) => state.selected), (_, selected) {
      if (selected != null) { FocusManager.instance.primaryFocus?.unfocus(); }
    });

    ref.listen(applyPropertyAddressVMProvider.select((state) => state.isMapVisible), (_, isMapVisible) {
      if (!isMapVisible) { setState(() => _focusedKey = null); }
    });

    final content = ApplyPropertyAddressContent(onFocusedKeyChange: (key) => setState(() => _focusedKey = key));

    return AppScaffold(
      title: '매물 등록',
      leftIcon: AppIcons.chevronLeftMD,
      onLeftTap: () => context.pop(),
      body: Column(
        children: [
          Expanded(
            child: state.isMapVisible
                ? AppKeyboardScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                    focusedKey: _focusedKey,
                    child: _desktopWidth(440, content),
                  )
                : _desktopWidth(480, content),
          ),
          _desktopWidth(480, _buttons(state, viewModel)),
        ],
      ),
    );
  }

  Widget _desktopWidth(double maxWidth, Widget child) {
    if (!context.isDesktop) { return child; }

    return Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child));
  }

  Widget _buttons(ApplyPropertyAddressViewState state, ApplyPropertyAddressVM viewModel) {
    return AppOverflowClip(
      sides: const [AppClipSide.top],
      overflow: AppShadow.top.blurRadius * 2,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        decoration: const BoxDecoration(
          color: StateColor.white,
          boxShadow: [AppShadow.top],
        ),
        child: Column(
          spacing: 6,
          children: [
            if (state.isMapVisible)
              FillButton(
                type: FillButtonType.gray,
                size: BoxButtonSize.large,
                text: '다시 입력',
                onTap: () => viewModel.action(const ApplyPropertyAddressAction.reset()),
              ),
            FillButton(
              type: state.isLocate ? FillButtonType.medium : FillButtonType.gray,
              size: BoxButtonSize.large,
              text: '다음',
              onTap: () => viewModel.action(const ApplyPropertyAddressAction.next()),
            ),
          ],
        ),
      ),
    );
  }
}
