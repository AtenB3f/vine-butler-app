import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/find_property/viewmodel/find_property_vm.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class FindPropertyTransaction extends ConsumerWidget {
  const FindPropertyTransaction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionType = ref.watch(findPropertyVMProvider.select((state) => state.transactionType));
    final viewModel = ref.read(findPropertyVMProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        AppFontStyle.bold1.text('거래 유형', TextColor.medium),
        Row(
          spacing: 6,
          children: [
            for (final type in FindPropertyVM.transactionTypeOptions)
              Expanded(
                child: OutlineButton(
                  type: transactionType == type ? type.buttonType : OutlineButtonType.gray,
                  size: BoxButtonSize.large,
                  text: type.label,
                  onTap: () => viewModel.action(FindPropertyAction.selectTransactionType(type)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
