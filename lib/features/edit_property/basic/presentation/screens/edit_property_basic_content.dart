import 'package:flutter/material.dart';
import 'package:vine_butler/features/edit_property/basic/presentation/screens/edit_property_basic_deal.dart';
import 'package:vine_butler/features/edit_property/basic/presentation/screens/edit_property_basic_header.dart';
import 'package:vine_butler/features/edit_property/basic/presentation/screens/edit_property_basic_options.dart';
import 'package:vine_butler/features/edit_property/basic/presentation/screens/edit_property_basic_owner.dart';

class EditPropertyBasicContent extends StatelessWidget {
  final String id;
  final void Function(GlobalKey key, bool isFocus) onFocus;

  const EditPropertyBasicContent({super.key, required this.id, required this.onFocus});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 40,
      children: [
        EditPropertyBasicHeader(id: id),
        EditPropertyBasicDeal(id: id, onFocus: onFocus),
        EditPropertyBasicOwner(id: id, onFocus: onFocus),
        EditPropertyBasicOptions(id: id, onFocus: onFocus),
      ],
    );
  }
}
