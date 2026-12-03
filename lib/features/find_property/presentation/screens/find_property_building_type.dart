import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/find_property/viewmodel/find_property_vm.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class FindPropertyBuildingType extends ConsumerWidget {
  const FindPropertyBuildingType({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final propertyTypes = ref.watch(findPropertyVMProvider.select((state) => state.propertyTypes));
    final viewModel = ref.read(findPropertyVMProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Row(
          spacing: 6,
          children: [
            AppFontStyle.bold1.text('건물 유형', TextColor.medium),
            AppFontStyle.body1.text('중복 선택 가능', TextColor.light),
          ],
        ),
        Column(
          spacing: 6,
          children: [
            for (final row in FindPropertyVM.propertyTypeOptions)
              Row(
                spacing: 6,
                children: [
                  for (final option in row)
                    Expanded(
                      child: FillButton(
                        type: propertyTypes.containsAll(option.types)
                            ? FillButtonType.light
                            : FillButtonType.gray,
                        size: BoxButtonSize.medium,
                        text: option.label,
                        onTap: () => viewModel.action(FindPropertyAction.togglePropertyType(option)),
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
