import 'package:flutter/material.dart';
import 'package:vine_butler/features/edit_property/presentation/screens/edit_property_deal.dart';
import 'package:vine_butler/features/edit_property/presentation/screens/edit_property_header.dart';
import 'package:vine_butler/features/edit_property/presentation/screens/edit_property_options.dart';
import 'package:vine_butler/features/edit_property/presentation/screens/edit_property_owner.dart';

class EditPropertyContent extends StatelessWidget {
  final String id;
  final void Function(GlobalKey key, bool isFocus) onFocus;

  const EditPropertyContent({super.key, required this.id, required this.onFocus});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 40,
      children: [
        EditPropertyHeader(id: id),
        EditPropertyDeal(id: id, onFocus: onFocus),
        EditPropertyOwner(id: id, onFocus: onFocus),
        EditPropertyOptions(id: id, onFocus: onFocus),
      ],
    );
  }
}
