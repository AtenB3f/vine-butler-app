import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/core/network/api_env.dart';
import 'package:vine_butler/core/router/app_router.dart';
import 'package:vine_butler/core/shared/app_manager.dart';
import 'package:vine_butler/features/map/viewmodel/map_vm.dart';
import 'package:vine_butler/features/map/presentation/view_state/map_property_card_view_state.dart';
import 'package:vine_butler/features/map/presentation/view_state/map_view_state.dart';
import 'package:vine_butler/features/map/presentation/screens/map_property_card.dart';
import 'package:vine_butler/features/map/presentation/screens/map_top_section.dart';
import 'package:vine_butler/features/property_filter/presentation/screens/property_filter_tags.dart';

class MapContent extends ConsumerStatefulWidget {
  const MapContent({super.key});

  @override
  ConsumerState<MapContent> createState() => _MapContentState();
}

class _MapContentState extends ConsumerState<MapContent> {
  double _cardHeight = 0;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mapVMProvider);
    final viewModel = ref.read(mapVMProvider.notifier);

    return Column(
      children: [
        if (context.isMobile)
          MapTopSection(
            query: state.query,
            filter: state.filter,
            onFilter: (data) => viewModel.action(MapAction.filter(data)),
            onClearQuery: () => viewModel.action(const MapAction.search('')),
            onMyLocationTap: () => viewModel.action(const MapAction.locate()),
          )
        else
          PropertyFilterTags(
            query: state.query,
            filter: state.filter,
            onFilter: (data) => viewModel.action(MapAction.filter(data)),
            onClearQuery: () => viewModel.action(const MapAction.search('')),
          ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: _map(state, viewModel)),
              if (context.isMobile)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _AnimatedCard(
                    selected: state.selected,
                    onTap: (id) => PropertyDetailRoute(id: id).push(context),
                    onHeight: (height) => setState(() => _cardHeight = height),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _map(MapViewState state, MapVM viewModel) {
    final viewState = NaverMapViewState(
      cameraLocation: (latitude: MapViewState.defaultLatitude, longitude: MapViewState.defaultLongitude),
      userLocation: state.userLocation,
      nearbyLocation: state.nearbyLocation,
      zoom: state.userLocation == null ? MapViewState.defaultZoom : MapViewState.userLocationZoom,
      clientId: ApiEnv.naverMapsClientId,
      webServiceUrl: ApiEnv.naverMapsWebServiceUrl,
      markers: state.markers,
      selectedMarkerId: state.selected?.id,
      isLoaded: state.isLoaded,
      cameraRequestId: state.cameraRequestId,
      coveredPadding: EdgeInsets.only(bottom: _cardHeight),
    );

    void onMarkerTap(String id) => viewModel.action(MapAction.select(id));
    void onMapTap() => viewModel.action(const MapAction.clear());

    return switch (defaultTargetPlatform) {
      TargetPlatform.android || TargetPlatform.iOS => NativeMap(
          viewState: viewState,
          onMarkerTap: onMarkerTap,
          onMapTap: onMapTap,
          onStopCamera: (camera) => viewModel.action(MapAction.moveCamera(camera)),
          onInit: () => AppManager.shared.mapImagesReady,
        ),
      TargetPlatform.macOS => MacMap(viewState: viewState, onMarkerTap: onMarkerTap, onMapTap: onMapTap),
      TargetPlatform.windows => WindowsMap(viewState: viewState, onMarkerTap: onMarkerTap, onMapTap: onMapTap),
      _ => const ColoredBox(color: BaseColor.light),
    };
  }
}

class _AnimatedCard extends StatefulWidget {
  final MapPropertyCardViewState? selected;
  final ValueChanged<String> onTap;
  final ValueChanged<double> onHeight;

  const _AnimatedCard({required this.selected, required this.onTap, required this.onHeight});

  @override
  State<_AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<_AnimatedCard> {
  static const Duration _duration = Duration(milliseconds: 250);

  final GlobalKey _cardKey = GlobalKey();
  late MapPropertyCardViewState? _card = widget.selected;
  double _height = 0;

  @override
  void didUpdateWidget(covariant _AnimatedCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.selected != null) { _card = widget.selected; }
  }

  void _reportHeight() {
    final height = _cardKey.currentContext?.size?.height;

    if (!mounted || height == null || height == _height) { return; }

    _height = height;
    widget.onHeight(height);
  }

  @override
  Widget build(BuildContext context) {
    final card = _card;
    final isVisible = widget.selected != null;

    WidgetsBinding.instance.addPostFrameCallback((_) => _reportHeight());

    return IgnorePointer(
      ignoring: !isVisible,
      child: AnimatedSlide(
        offset: isVisible ? Offset.zero : const Offset(0, 1),
        duration: _duration,
        curve: Curves.easeOutCubic,
        child: card == null ? const SizedBox.shrink() : MapPropertyCard(key: _cardKey, viewState: card, onTap: () => widget.onTap(card.id)),
      ),
    );
  }
}
