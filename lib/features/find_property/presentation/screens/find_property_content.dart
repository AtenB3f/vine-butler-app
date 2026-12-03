import 'package:flutter/material.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/find_property/presentation/screens/find_property_building_type.dart';
import 'package:vine_butler/features/find_property/presentation/screens/find_property_price.dart';
import 'package:vine_butler/features/find_property/presentation/screens/find_property_transaction.dart';

class FindPropertyContent extends StatelessWidget {
  final FocusNode priceFocusNode;
  final GlobalKey priceKey;

  const FindPropertyContent({super.key, required this.priceFocusNode, required this.priceKey});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 40,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 100, bottom: 16),
          child: AppFontStyle.header1.text('이런 집을 찾고있어요.', TextColor.dark),
        ),
        const FindPropertyTransaction(),
        const FindPropertyBuildingType(),
        FindPropertyPrice(focusNode: priceFocusNode, priceKey: priceKey),
      ],
    );
  }
}
