import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/find_property/viewmodel/find_property_vm.dart';
import 'package:vine_butler/features/find_property/presentation/view_state/find_property_view_state.dart';
import 'package:vine_butler/features/find_property/presentation/screens/find_property_content.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class FindPropertyScreen extends ConsumerStatefulWidget {
  const FindPropertyScreen({super.key});

  @override
  ConsumerState<FindPropertyScreen> createState() => _FindPropertyScreenState();
}

class _FindPropertyScreenState extends ConsumerState<FindPropertyScreen> {
  final FocusNode _priceFocusNode = FocusNode();
  final GlobalKey _priceKey = GlobalKey();
  GlobalKey? _focusedKey;

  FindPropertyVM get _viewModel => ref.read(findPropertyVMProvider.notifier);

  @override
  void initState() {
    super.initState();
    _priceFocusNode.addListener(_onPriceFocus);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreFocus());
  }

  /// provider가 화면보다 오래 유지되므로 다시 들어왔을 때 입력 중이던 칸에 포커스를 되돌림
  void _restoreFocus() {
    if (ref.read(findPropertyVMProvider).editingField != null) { _priceFocusNode.requestFocus(); }
  }

  @override
  void dispose() {
    _priceFocusNode.removeListener(_onPriceFocus);
    _priceFocusNode.dispose();
    super.dispose();
  }

  void _onPriceFocus() {
    setState(() => _focusedKey = _priceFocusNode.hasFocus ? _priceKey : null);

    if (_priceFocusNode.hasFocus) {
      _viewModel.action(const FindPropertyAction.edit(FindPropertyPriceField.price));
    } else if (ref.read(findPropertyVMProvider).editingField != null) {
      _viewModel.action(const FindPropertyAction.edit(null));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(findPropertyVMProvider);
    final viewModel = _viewModel;

    ref.handleEvent(
      findPropertyVMProvider.select((state) => state.navigateTo),
      consume: () => viewModel.action(const FindPropertyAction.navigate()),
      onEvent: (location) => context.go(location),
    );

    ref.listen(findPropertyVMProvider.select((state) => state.editingField), (_, field) {
      if (field == null && _priceFocusNode.hasFocus) { _priceFocusNode.unfocus(); }
      if (field != null && !_priceFocusNode.hasFocus) { _priceFocusNode.requestFocus(); }
    });

    return AppScaffold(
      title: '매물 찾기',
      leftIcon: AppIcons.chevronLeftMD,
      onLeftTap: () => context.pop(),
      body: Column(
        children: [
          Expanded(
            child: AppKeyboardScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
              focusedKey: _focusedKey,
              child: _desktopWidth(440, FindPropertyContent(priceFocusNode: _priceFocusNode, priceKey: _priceKey)),
            ),
          ),
          _desktopWidth(
            480,
            PriceKeypad.animated(
              keypad: state.editingField == null ? null : _keypad(state, viewModel),
              placeholder: _nextButton(viewModel),
            ),
          ),
        ],
      ),
    );
  }

  Widget _desktopWidth(double maxWidth, Widget child) {
    if (!context.isDesktop) { return child; }

    return Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child));
  }

  PriceKeypad _keypad(FindPropertyViewState state, FindPropertyVM viewModel) {
    return PriceKeypad(
      key: const ValueKey(FindPropertyPriceField.price),
      viewState: PriceKeypadViewState(value: state.price.toInt()),
      onChanged: (value) => viewModel.action(FindPropertyAction.price(FindPropertyPriceField.price, value.toDouble())),
      onConfirm: () => viewModel.action(const FindPropertyAction.next()),
    );
  }

  Widget _nextButton(FindPropertyVM viewModel) {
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
          text: '다음',
          onTap: () => viewModel.action(const FindPropertyAction.confirm()),
        ),
      ),
    );
  }
}
