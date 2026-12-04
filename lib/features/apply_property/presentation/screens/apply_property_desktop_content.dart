import 'package:flutter/material.dart';
import 'package:vine_butler/features/apply_property/presentation/screens/apply_property_content.dart';

class ApplyPropertyDesktopContent extends StatelessWidget {
  final ValueChanged<GlobalKey?> onFocusedKeyChange;

  const ApplyPropertyDesktopContent({super.key, required this.onFocusedKeyChange});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: ApplyPropertyContent(onFocusedKeyChange: onFocusedKeyChange),
    );
  }
}
