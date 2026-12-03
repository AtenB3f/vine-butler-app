import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/extra/viewmodel/apply_property_extra_vm.dart';
import 'package:vine_butler/features/apply_property/extra/presentation/view_state/apply_property_extra_view_state.dart';
import 'package:vine_butler/shared/utils/utils.dart';

class ApplyPropertyExtraMoveInDate extends ConsumerWidget {
  const ApplyPropertyExtraMoveInDate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(applyPropertyExtraVMProvider);
    final viewModel = ref.read(applyPropertyExtraVMProvider.notifier);
    final moveInDate = state.moveInDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        AppFontStyle.bold1.text('입주 가능일', TextColor.medium),
        SizedBox(
          width: double.infinity,
          child: Row(
            spacing: 6,
            children: [
              Expanded(
                child: Pressable(
                  onTap: () => _pickMoveInDate(context, state, viewModel),
                  child: Row(
                    spacing: 6,
                    children: [
                      AppIcons.calendarMD(TextColor.dark),
                      Expanded(
                        child: AppFontStyle.bold3.text(
                          formatMoveInDate(moveInDate),
                          TextColor.dark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AppToggleCheck(
                viewState: AppToggleCheckViewState(
                  status: state.isFlexibleMoveInDate ? AppToggleCheckStatus.on : AppToggleCheckStatus.off,
                  text: '협의 가능',
                ),
                onTap: () => viewModel.action(const ApplyPropertyExtraAction.toggleFlexibleMoveInDate()),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickMoveInDate(BuildContext context, ApplyPropertyExtraViewState state, ApplyPropertyExtraVM viewModel) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = await showDatePicker(
      context: context,
      initialDate: state.moveInDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 5, today.month, today.day),
    );

    if (date != null) { viewModel.action(ApplyPropertyExtraAction.changeMoveInDate(date)); }
  }
}
