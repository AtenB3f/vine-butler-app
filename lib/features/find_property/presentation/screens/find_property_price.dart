import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/find_property/viewmodel/find_property_vm.dart';
import 'package:vine_butler/features/find_property/presentation/view_state/find_property_view_state.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class FindPropertyPrice extends ConsumerWidget {
  final FocusNode focusNode;
  final GlobalKey priceKey;

  const FindPropertyPrice({super.key, required this.focusNode, required this.priceKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(findPropertyVMProvider);
    final viewModel = ref.read(findPropertyVMProvider.notifier);

    return Column(
      key: priceKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        AppFontStyle.bold1.text('금액', TextColor.medium),
        Focus(
          focusNode: focusNode,
          child: PriceField(
            viewState: PriceFieldViewState(
              text: state.price.formattedKRW,
              subText: state.price == 0 ? null : '${state.price.formattedNumber}원',
              isFocused: state.editingField == FindPropertyPriceField.price,
            ),
            onTap: focusNode.requestFocus,
            onClear: () => viewModel.action(const FindPropertyAction.price(FindPropertyPriceField.price)),
          ),
        ),
      ],
    );
  }
}
