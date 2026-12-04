import 'package:flutter/material.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/property_detail/presentation/view_state/property_detail_view_state.dart';

class PropertyDetailOwner extends StatelessWidget {
  final PropertyDetailData data;
  final ValueChanged<PropertyDetailCall>? onCall;

  const PropertyDetailOwner({super.key, required this.data, this.onCall});

  @override
  Widget build(BuildContext context) {
    final agentCall = data.agentCall;

    return Column(
      spacing: 14,
      children: [
        Row(
          spacing: 8,
          children: [
            _optionTitle('집주인'),
            const Spacer(),
            _phone(data.ownerCall, AppIcons.callSM(BaseColor.dark)),
          ],
        ),
        if (agentCall != null) ... [
          Row(
            spacing: 8,
            children: [
              _optionTitle('공인중개'),
              const Spacer(),
              if (data.agentCompany case final agentCompany?) ... [
                AppFontStyle.body2.text(agentCompany, TextColor.medium),
              ],
              _phone(agentCall, AppIcons.callSM()),
            ],
          )
        ]
      ],
    );
  }

  Text _optionTitle(String title) {
    return AppFontStyle.body1.text(title, TextColor.light);
  }

  Widget _phone(PropertyDetailCall call, Widget icon) {
    final onCall = this.onCall;
    final phone = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        icon,
        AppFontStyle.body3.text(call.phone, TextColor.dark),
      ],
    );

    if (onCall == null) { return phone; }

    return Pressable(onTap: () => onCall(call), child: phone);
  }
}
