import 'package:flutter/material.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/presentation/screens/apply_property_content.dart';

class ApplyPropertyMobileContent extends StatelessWidget {
  final ValueChanged<GlobalKey?> onFocusedKeyChange;

  const ApplyPropertyMobileContent({super.key, required this.onFocusedKeyChange});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 40,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 64),
          child: AppFontStyle.header1.text('이 집을 맡길게요.', TextColor.dark),
        ),
        ApplyPropertyContent(onFocusedKeyChange: onFocusedKeyChange),
      ],
    );
  }
}
