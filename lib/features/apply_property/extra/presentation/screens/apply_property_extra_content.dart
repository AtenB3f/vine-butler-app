import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/extra/viewmodel/apply_property_extra_vm.dart';
import 'package:vine_butler/features/apply_property/extra/presentation/screens/apply_property_extra_furniture.dart';
import 'package:vine_butler/features/apply_property/extra/presentation/screens/apply_property_extra_move_in_date.dart';
import 'package:vine_butler/features/apply_property/extra/presentation/screens/apply_property_extra_options.dart';
import 'package:vine_butler/features/apply_property/extra/presentation/screens/apply_property_extra_room_count.dart';

class ApplyPropertyExtraContent extends ConsumerWidget {
  final TextEditingController memoController;
  final GlobalKey memoKey;
  final ValueChanged<bool> onMemoFocus;

  const ApplyPropertyExtraContent({
    super.key,
    required this.memoController,
    required this.memoKey,
    required this.onMemoFocus,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(applyPropertyExtraVMProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 40,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 64),
          child: AppFontStyle.header1.text('추가 정보를 입력해주세요.', TextColor.dark),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 40,
          children: [
            const ApplyPropertyExtraOptions(),
            const ApplyPropertyExtraMoveInDate(),
            const ApplyPropertyExtraRoomCount(),
            const ApplyPropertyExtraFurniture(),
            AppTextField(
              key: memoKey,
              viewState: const AppTextFieldViewState(
                status: AppTextFieldStatus.normal,
                title: '메모',
                placeholder: '추가 정보를 입력하세요.',
              ),
              controller: memoController,
              onChange: (memo) => viewModel.action(ApplyPropertyExtraAction.changeMemo(memo)),
              onFocus: onMemoFocus,
            ),
          ],
        ),
      ],
    );
  }
}
