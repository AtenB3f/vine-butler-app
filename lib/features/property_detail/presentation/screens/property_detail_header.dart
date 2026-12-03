import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/property_detail/presentation/view_state/property_detail_view_state.dart';
import 'package:vine_butler/features/property_detail/presentation/screens/property_detail_address.dart';
import 'package:vine_butler/features/property_detail/presentation/screens/property_detail_media.dart';
import 'package:vine_butler/features/property_detail/viewmodel/property_detail_vm.dart';

class PropertyDetailHeader extends ConsumerWidget {
  final String id;
  final PropertyDetailData data;
  final bool isMapVisible;

  const PropertyDetailHeader({super.key, required this.id, required this.data, required this.isMapVisible});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (context.isMobile || data.isImages)
          PropertyDetailMedia(
            data: data,
            isMapVisible: isMapVisible,
            onToggleMap: () => ref.read(propertyDetailVMProvider(id).notifier).action(const PropertyDetailAction.toggleMap()),
          ),
        PropertyDetailAddress(data: data),
      ],
    );
  }
}
