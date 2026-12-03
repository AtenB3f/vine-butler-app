import 'package:flutter/material.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/apply_property/owner/presentation/screens/apply_property_owner_fields.dart';
import 'package:vine_butler/shared/utils/utils.dart';

class ApplyPropertyOwnerContent extends StatelessWidget {
  final TextEditingController nameController;
  final PhoneNumberEditingController phoneController;
  final GlobalKey nameKey;
  final GlobalKey phoneKey;
  final void Function(GlobalKey key, bool isFocus) onFocus;

  const ApplyPropertyOwnerContent({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.nameKey,
    required this.phoneKey,
    required this.onFocus,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 40,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 64),
          child: AppFontStyle.header1.text('성함과 휴대폰 번호를\n알려주세요.', TextColor.dark),
        ),
        ApplyPropertyOwnerFields(
          nameController: nameController,
          phoneController: phoneController,
          nameKey: nameKey,
          phoneKey: phoneKey,
          onFocus: onFocus,
        ),
      ],
    );
  }
}
