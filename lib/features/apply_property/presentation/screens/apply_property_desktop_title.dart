import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vine_butler/components/components.dart';

class ApplyPropertyDesktopTitle extends StatelessWidget {
  const ApplyPropertyDesktopTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          spacing: 10,
          children: [
            SvgPicture.asset('assets/icons/Property_Apply.svg', width: 240, height: 120, fit: BoxFit.contain),
            AppFontStyle.header1.text('이 집을 맡길게요.', TextColor.dark),
          ],
        ),
      ),
    );
  }
}
