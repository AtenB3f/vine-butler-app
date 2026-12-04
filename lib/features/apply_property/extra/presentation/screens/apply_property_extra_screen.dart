import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/extra/viewmodel/apply_property_extra_vm.dart';
import 'package:vine_butler/features/apply_property/extra/presentation/screens/apply_property_extra_content.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class ApplyPropertyExtraScreen extends ConsumerStatefulWidget {
  const ApplyPropertyExtraScreen({super.key});

  @override
  ConsumerState<ApplyPropertyExtraScreen> createState() => _ApplyPropertyExtraScreenState();
}

class _ApplyPropertyExtraScreenState extends ConsumerState<ApplyPropertyExtraScreen> {
  late final TextEditingController _memoController =
      TextEditingController(text: ref.read(applyPropertyExtraVMProvider).memo);
  final GlobalKey _memoKey = GlobalKey();
  GlobalKey? _focusedKey;

  @override
  void dispose() {
    _memoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.read(applyPropertyExtraVMProvider.notifier);

    ref.handleEvent(
      applyPropertyExtraVMProvider.select((state) => state.navigateTo),
      consume: () => viewModel.action(const ApplyPropertyExtraAction.navigate()),
      onEvent: (location) => context.go(location),
    );

    ref.handleEvent(
      applyPropertyExtraVMProvider.select((state) => state.errorMessage),
      consume: () => viewModel.action(const ApplyPropertyExtraAction.clearError()),
      onEvent: (message) => showAppToast(
        context,
        AppToastViewState(type: AppToastType.warning, text: message, hasLink: false),
      ),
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
              child: _desktopWidth(
                440,
                ApplyPropertyExtraContent(
                  memoController: _memoController,
                  memoKey: _memoKey,
                  onMemoFocus: (isFocus) => setState(() => _focusedKey = isFocus ? _memoKey : null),
                ),
              ),
            ),
          ),
          _desktopWidth(480, _saveButton(viewModel)),
        ],
      ),
    );
  }

  Widget _desktopWidth(double maxWidth, Widget child) {
    if (!context.isDesktop) { return child; }

    return Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child));
  }

  Widget _saveButton(ApplyPropertyExtraVM viewModel) {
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
          type: FillButtonType.medium,
          size: BoxButtonSize.large,
          text: '저장',
          onTap: () => viewModel.action(const ApplyPropertyExtraAction.save()),
        ),
      ),
    );
  }
}
