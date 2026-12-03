import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/apply_property_type_vm.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class ApplyPropertyBuildingType extends ConsumerWidget {
  const ApplyPropertyBuildingType({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(applyPropertyTypeVMProvider);
    final viewModel = ref.read(applyPropertyTypeVMProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        AppFontStyle.bold1.text('건물 유형', TextColor.medium),
        Column(
          spacing: 6,
          children: [
            for (final row in ApplyPropertyTypeVM.propertyTypeOptions)
              Row(
                spacing: 6,
                children: [
                  for (final option in row)
                    Expanded(
                      child: FillButton(
                        type: state.propertyType == option ? FillButtonType.light : FillButtonType.gray,
                        size: BoxButtonSize.medium,
                        text: option.label,
                        onTap: () => viewModel.action(ApplyPropertyTypeAction.selectPropertyType(option)),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
