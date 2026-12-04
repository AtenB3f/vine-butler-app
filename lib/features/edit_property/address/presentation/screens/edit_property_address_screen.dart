import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/edit_property/address/viewmodel/edit_property_address_vm.dart';
import 'package:vine_butler/features/edit_property/address/presentation/view_state/edit_property_address_view_state.dart';
import 'package:vine_butler/features/edit_property/address/presentation/screens/edit_property_address_content.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class EditPropertyAddressScreen extends ConsumerStatefulWidget {
  final String id;

  const EditPropertyAddressScreen({super.key, required this.id});

  @override
  ConsumerState<EditPropertyAddressScreen> createState() => _EditPropertyAddressScreenState();
}

class _EditPropertyAddressScreenState extends ConsumerState<EditPropertyAddressScreen> {
  late final TextEditingController _detailController;
  final TextEditingController _queryController = TextEditingController();
  final GlobalKey _detailKey = GlobalKey();
  GlobalKey? _focusedKey;

  EditPropertyAddressVM get _viewModel => ref.read(editPropertyAddressVMProvider(widget.id).notifier);

  @override
  void initState() {
    super.initState();
    _detailController = TextEditingController(text: ref.read(editPropertyAddressVMProvider(widget.id)).detailAddress);
  }

  @override
  void dispose() {
    _detailController.dispose();
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = editPropertyAddressVMProvider(widget.id);
    final state = ref.watch(provider);

    ref.handleEvent(
      provider.select((state) => state.isCompleted ? true : null),
      consume: () => _viewModel.action(const EditPropertyAddressAction.consume()),
      onEvent: (_) => context.pop(),
    );

    ref.handleEvent(
      provider.select((state) => state.errorMessage),
      consume: () => _viewModel.action(const EditPropertyAddressAction.clearError()),
      onEvent: (message) => showAppToast(
        context,
        AppToastViewState(type: AppToastType.warning, text: message, hasLink: false),
      ),
    );

    ref.listen(provider.select((state) => state.step), (_, step) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() => _focusedKey = null);

      if (step == EditPropertyAddressStep.confirm) { _detailController.clear(); }
    });

    final content = EditPropertyAddressContent(
      id: widget.id,
      detailController: _detailController,
      queryController: _queryController,
      detailKey: _detailKey,
      onDetailFocus: (isFocus) => setState(() => _focusedKey = isFocus ? _detailKey : null),
    );

    return AppScaffold(
      title: '매물 정보 수정',
      leftIcon: AppIcons.closeLG,
      onLeftTap: () => context.pop(),
      rightIcon: state.step == EditPropertyAddressStep.detail ? AppIcons.checkLG : null,
      onRightTap: () => _viewModel.action(const EditPropertyAddressAction.saveDetail()),
      body: switch (state.step) {
        EditPropertyAddressStep.detail => _scrollView(content),
        EditPropertyAddressStep.search => _desktopWidth(480, content),
        EditPropertyAddressStep.confirm => Column(
            children: [
              Expanded(child: _scrollView(content)),
              _desktopWidth(480, _confirmButtons(state)),
            ],
          ),
      },
    );
  }

  Widget _scrollView(Widget child) {
    return AppKeyboardScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      focusedKey: _focusedKey,
      child: _desktopWidth(440, child),
    );
  }

  Widget _desktopWidth(double maxWidth, Widget child) {
    if (!context.isDesktop) { return child; }

    return Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child));
  }

  Widget _confirmButtons(EditPropertyAddressViewState state) {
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
            FillButton(
              type: FillButtonType.gray,
              size: BoxButtonSize.large,
              text: '다시 입력',
              onTap: () => _viewModel.action(const EditPropertyAddressAction.retry()),
            ),
            FillButton(
              type: state.isLocate ? FillButtonType.medium : FillButtonType.gray,
              size: BoxButtonSize.large,
              text: '저장',
              onTap: () => _viewModel.action(const EditPropertyAddressAction.saveAddress()),
            ),
          ],
        ),
      ),
    );
  }
}
