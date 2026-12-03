import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/owner/viewmodel/apply_property_owner_vm.dart';
import 'package:vine_butler/shared/utils/utils.dart';

class ApplyPropertyOwnerFields extends ConsumerWidget {
  final TextEditingController nameController;
  final PhoneNumberEditingController phoneController;
  final GlobalKey nameKey;
  final GlobalKey phoneKey;
  final void Function(GlobalKey key, bool isFocus) onFocus;

  const ApplyPropertyOwnerFields({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.nameKey,
    required this.phoneKey,
    required this.onFocus,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPhoneError = ref.watch(applyPropertyOwnerVMProvider.select((state) => state.isPhoneError));
    final viewModel = ref.read(applyPropertyOwnerVMProvider.notifier);

    return Column(
      spacing: 16,
      children: [
        AppTextField(
          key: nameKey,
          viewState: const AppTextFieldViewState(
            status: AppTextFieldStatus.normal,
            title: '이름',
            placeholder: '이름을 입력하세요.',
            inputAction: AppTextFieldInputAction.next,
          ),
          controller: nameController,
          onChange: (name) => viewModel.action(ApplyPropertyOwnerAction.changeName(name)),
          onFocus: (isFocus) => onFocus(nameKey, isFocus),
        ),
        AppTextField(
          key: phoneKey,
          viewState: AppTextFieldViewState(
            status: isPhoneError ? AppTextFieldStatus.error : AppTextFieldStatus.normal,
            title: '전화번호',
            placeholder: '숫자만 입력해주세요.',
            keyboardType: AppTextFieldKeyboardType.number,
            errorText: '전화번호 형식이 올바르지 않습니다.',
          ),
          controller: phoneController,
          onChange: (phone) => viewModel.action(ApplyPropertyOwnerAction.changePhone(phone)),
          onFocus: (isFocus) => onFocus(phoneKey, isFocus),
        ),
      ],
    );
  }
}
