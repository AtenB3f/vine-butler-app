import 'package:flutter/material.dart';
import 'package:vine_butler/components/components.dart';

class PropertyWriteHeader extends StatelessWidget {
  const PropertyWriteHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        AppFontStyle.header1.text('포스트가 생성되었습니다.', TextColor.dark),
        AppFontStyle.body2.text(
          context.isMobile
              ? '생성된 포스트는 기기에 저장되어 페이지를\n나가도 다시 확인하실 수 있습니다.\n앱 삭제 시 저장된 포스트는 지워집니다.'
              : '생성된 포스트는 기기에 저장되어 페이지를\n나가도 다시 확인하실 수 있습니다. 앱 삭제 시 저장된 포스트는 지워집니다.',
          TextColor.medium,
        ),
      ],
    );
  }
}
