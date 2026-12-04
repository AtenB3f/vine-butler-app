import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/owner/viewmodel/apply_property_owner_vm.dart';
import 'package:vine_butler/features/apply_property/owner/presentation/view_state/apply_property_owner_view_state.dart';
import 'package:vine_butler/features/apply_property/owner/presentation/screens/apply_property_owner_content.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';
import 'package:vine_butler/shared/utils/utils.dart';

class ApplyPropertyOwnerScreen extends ConsumerStatefulWidget {
  const ApplyPropertyOwnerScreen({super.key});

  @override
  ConsumerState<ApplyPropertyOwnerScreen> createState() => _ApplyPropertyOwnerScreenState();
}

class _ApplyPropertyOwnerScreenState extends ConsumerState<ApplyPropertyOwnerScreen> {
  late final TextEditingController _nameController =
      TextEditingController(text: ref.read(applyPropertyOwnerVMProvider).name);
  late final PhoneNumberEditingController _phoneController =
      PhoneNumberEditingController(text: ref.read(applyPropertyOwnerVMProvider).phone);
  final GlobalKey _nameKey = GlobalKey();
  final GlobalKey _phoneKey = GlobalKey();
  GlobalKey? _focusedKey;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(applyPropertyOwnerVMProvider);
    final viewModel = ref.read(applyPropertyOwnerVMProvider.notifier);

    ref.handleEvent(
      applyPropertyOwnerVMProvider.select((state) => state.navigateTo),
      consume: () => viewModel.action(const ApplyPropertyOwnerAction.navigate()),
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
              child: _desktopWidth(
                440,
                ApplyPropertyOwnerContent(
                  nameController: _nameController,
                  phoneController: _phoneController,
                  nameKey: _nameKey,
                  phoneKey: _phoneKey,
                  onFocus: _focus,
                ),
              ),
            ),
          ),
          _desktopWidth(480, _nextButton(state, viewModel)),
        ],
      ),
    );
  }

  Widget _nextButton(ApplyPropertyOwnerViewState state, ApplyPropertyOwnerVM viewModel) {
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
          onTap: () => viewModel.action(const ApplyPropertyOwnerAction.next()),
        ),
      ),
    );
  }

  Widget _desktopWidth(double maxWidth, Widget child) {
    if (!context.isDesktop) { return child; }

    return Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child));
  }

  void _focus(GlobalKey key, bool isFocus) {
    if (isFocus) {
      setState(() => _focusedKey = key);
    } else if (_focusedKey == key) {
      setState(() => _focusedKey = null);
    }
  }
}
