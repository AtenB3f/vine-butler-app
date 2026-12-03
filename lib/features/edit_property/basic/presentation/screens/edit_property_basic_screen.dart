import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/edit_property/basic/viewmodel/edit_property_basic_vm.dart';
import 'package:vine_butler/features/edit_property/basic/presentation/view_state/edit_property_basic_view_state.dart';
import 'package:vine_butler/features/edit_property/basic/presentation/screens/edit_property_basic_content.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class EditPropertyBasicScreen extends ConsumerWidget {
  final String id;

  const EditPropertyBasicScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(editPropertyBasicVMProvider(id));
    final viewModel = ref.read(editPropertyBasicVMProvider(id).notifier);

    ref.handleEvent(
      editPropertyBasicVMProvider(id).select((state) => state.event),
      consume: () => viewModel.action(const EditPropertyBasicAction.consume()),
      onEvent: (event) => _onEvent(context, event),
    );

    return AppScaffold(
      title: '매물 정보 수정',
      leftIcon: AppIcons.closeLG,
      onLeftTap: () => context.pop(),
      rightIcon: AppIcons.checkLG,
      onRightTap: () => viewModel.action(const EditPropertyBasicAction.save()),
      body: switch (state.status) {
        EditPropertyStatus.loading => const Center(
            child: AppLoadingSpinner(viewState: AppLoadingSpinnerViewState(size: AppLoadingSpinnerSize.large)),
          ),
        EditPropertyStatus.notFound => Center(child: AppFontStyle.body3.text('매물을 찾을 수 없습니다.', TextColor.medium)),
        EditPropertyStatus.loaded => _EditPropertyBasicForm(id: id),
      },
    );
  }

  void _onEvent(BuildContext context, EditPropertyEvent event) {
    switch (event) {
      case EditPropertyEvent.save:
        showAppToast(context, const AppToastViewState(type: AppToastType.check, text: '매물 정보가 수정되었습니다.', hasLink: false));
        context.pop();

      case EditPropertyEvent.failSave:
        showAppToast(
          context,
          const AppToastViewState(type: AppToastType.warning, text: '매물 정보를 수정하지 못했습니다. 다시 시도해주세요.', hasLink: false),
        );

      case EditPropertyEvent.invalidPrice:
        showAppToast(
          context,
          const AppToastViewState(type: AppToastType.warning, text: '거래 금액을 입력해주세요.', hasLink: false),
        );

      case EditPropertyEvent.invalidOwner:
        showAppToast(
          context,
          const AppToastViewState(type: AppToastType.warning, text: '임대인 이름과 휴대폰 번호를 확인해주세요.', hasLink: false),
        );
    }
  }
}

class _EditPropertyBasicForm extends ConsumerStatefulWidget {
  final String id;

  const _EditPropertyBasicForm({required this.id});

  @override
  ConsumerState<_EditPropertyBasicForm> createState() => _EditPropertyBasicFormState();
}

class _EditPropertyBasicFormState extends ConsumerState<_EditPropertyBasicForm> {
  GlobalKey? _focusedKey;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(editPropertyBasicVMProvider(widget.id));
    final editingField = state.editingField;

    return Column(
      children: [
        Expanded(
          child: AppKeyboardScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            focusedKey: _focusedKey,
            child: EditPropertyBasicContent(id: widget.id, onFocus: _focus),
          ),
        ),
        PriceKeypad.animated(keypad: editingField == null ? null : _keypad(state, editingField)),
      ],
    );
  }

  PriceKeypad _keypad(EditPropertyBasicViewState state, EditPropertyPriceField field) {
    final viewModel = ref.read(editPropertyBasicVMProvider(widget.id).notifier);
    final amount = switch (field) {
      EditPropertyPriceField.price => state.price,
      EditPropertyPriceField.monthlyRent => state.monthlyRent,
      EditPropertyPriceField.maintenanceCost => state.maintenanceCost,
    };

    return PriceKeypad(
      key: ValueKey(field),
      viewState: PriceKeypadViewState(value: amount.toInt()),
      onChanged: (value) => viewModel.action(switch (field) {
        EditPropertyPriceField.price => EditPropertyBasicAction.changePrice(value.toDouble()),
        EditPropertyPriceField.monthlyRent => EditPropertyBasicAction.changeMonthlyRent(value.toDouble()),
        EditPropertyPriceField.maintenanceCost => EditPropertyBasicAction.changeMaintenanceCost(value.toDouble()),
      }),
      onConfirm: () => viewModel.action(const EditPropertyBasicAction.next()),
    );
  }

  void _focus(GlobalKey key, bool isFocus) {
    if (isFocus) {
      setState(() => _focusedKey = key);
    } else if (_focusedKey == key) {
      setState(() => _focusedKey = null);
    }
  }
}
