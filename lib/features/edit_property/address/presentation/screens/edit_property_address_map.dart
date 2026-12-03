import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/edit_property/address/viewmodel/edit_property_address_vm.dart';
import 'package:vine_butler/core/network/api_env.dart';
import 'package:vine_butler/core/shared/app_manager.dart';

class EditPropertyAddressMap extends ConsumerWidget {
  final String id;

  const EditPropertyAddressMap({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final located = ref.watch(editPropertyAddressVMProvider(id).select((state) => state.located));

    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: AspectRatio(
        aspectRatio: 1,
        child: located == null
            ? const ColoredBox(color: BaseColor.light)
            : _map(located.latitude, located.longitude),
      ),
    );
  }

  Widget _map(double latitude, double longitude) {
    final viewState = NaverMapViewState(
      cameraLocation: (latitude: latitude, longitude: longitude),
      markers: [NaverMarkerViewState(id: 'position', latitude: latitude, longitude: longitude)],
      selectedMarkerId: 'position',
      clientId: ApiEnv.naverMapsClientId,
      webServiceUrl: ApiEnv.naverMapsWebServiceUrl,
    );

    return switch (defaultTargetPlatform) {
      TargetPlatform.android || TargetPlatform.iOS => NativeMap(viewState: viewState, onInit: () => AppManager.shared.mapImagesReady),
      TargetPlatform.macOS => MacMap(viewState: viewState),
      TargetPlatform.windows => WindowsMap(viewState: viewState),
      _ => const ColoredBox(color: BaseColor.light),
    };
  }
}
