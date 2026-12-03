import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/core/router/app_router.dart';
import 'package:vine_butler/features/property_detail/presentation/view_state/property_detail_view_state.dart';
import 'package:vine_butler/features/property_detail/presentation/screens/property_detail_content.dart';
import 'package:vine_butler/features/property_detail/viewmodel/property_detail_vm.dart';

/// 데스크톱 지도 탭 오른쪽 매물 상세
class MapDetailSide extends ConsumerWidget {
  final String id;

  const MapDetailSide({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(propertyDetailVMProvider(id).select((state) => state.status));

    return AppScaffold(
      title: '매물 정보',
      rightIcon: (color) => AppIcons.iconMD('Expand_MD', color),
      onRightTap: () => PropertyDetailRoute(id: id).push(context),
      body: status == PropertyDetailStatus.loaded
          ? SingleChildScrollView(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 40),
              child: PropertyDetailContent(id: id),
            )
          : PropertyDetailContent(id: id),
    );
  }
}
