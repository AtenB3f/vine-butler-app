import 'package:flutter/painting.dart';
import 'package:vine_butler/components/color.dart';

class NaverMapViewState {
  final ({double latitude, double longitude}) cameraLocation;
  final ({double latitude, double longitude})? userLocation;
  final ({double latitude, double longitude})? nearbyLocation;
  final double zoom;
  final String clientId;
  final String webServiceUrl;
  final List<NaverMarkerViewState> markers;
  final String? selectedMarkerId;
  final bool isLoaded;
  final int cameraRequestId;
  final EdgeInsets coveredPadding;

  const NaverMapViewState({
    required this.clientId,
    required this.webServiceUrl,
    required this.cameraLocation,
    this.userLocation,
    this.nearbyLocation,
    this.zoom = 16,
    this.markers = const [],
    this.selectedMarkerId,
    this.isLoaded = true,
    this.cameraRequestId = 0,
    this.coveredPadding = EdgeInsets.zero,
  });

  NaverMarkerViewState? get selectedMarker => markers.where((marker) => marker.id == selectedMarkerId).firstOrNull;

  NaverMapCameraRequest get cameraRequest => NaverMapCameraRequest(
        cameraLocation: cameraLocation,
        userLocation: userLocation,
        zoom: zoom,
        isLoaded: isLoaded,
        requestId: cameraRequestId,
      );

  NaverMapFocusRequest? get focusRequest {
    final markerId = selectedMarkerId;

    return markerId == null ? null : NaverMapFocusRequest(markerId: markerId, coveredPadding: coveredPadding);
  }
}

class NaverMapCameraRequest {
  final ({double latitude, double longitude}) cameraLocation;
  final ({double latitude, double longitude})? userLocation;
  final double zoom;
  final bool isLoaded;
  final int requestId;

  const NaverMapCameraRequest({
    required this.cameraLocation,
    required this.userLocation,
    required this.zoom,
    required this.isLoaded,
    required this.requestId,
  });

  @override
  bool operator ==(Object other) =>
      other is NaverMapCameraRequest &&
      other.cameraLocation == cameraLocation &&
      other.userLocation == userLocation &&
      other.zoom == zoom &&
      other.isLoaded == isLoaded &&
      other.requestId == requestId;

  @override
  int get hashCode => Object.hash(cameraLocation, userLocation, zoom, isLoaded, requestId);
}

class NaverMapFocusRequest {
  final String markerId;
  final EdgeInsets coveredPadding;

  const NaverMapFocusRequest({required this.markerId, required this.coveredPadding});

  ({double x, double y}) pivot(Size size) {
    if (size.isEmpty) { return (x: 0.5, y: 0.5); }

    final x = coveredPadding.left + (size.width - coveredPadding.horizontal) / 2;
    final y = coveredPadding.top + (size.height - coveredPadding.vertical) / 2;

    return (x: (x / size.width).clamp(0, 1), y: (y / size.height).clamp(0, 1));
  }

  @override
  bool operator ==(Object other) =>
      other is NaverMapFocusRequest && other.markerId == markerId && other.coveredPadding == coveredPadding;

  @override
  int get hashCode => Object.hash(markerId, coveredPadding);
}

/// 카메라가 멈춘 시점의 지도 상태 (중심, zoom, 화면에 보이는 범위)
class NaverMapCamera {
  final ({double latitude, double longitude}) center;
  final double zoom;
  final ({double latitude, double longitude}) southWest;
  final ({double latitude, double longitude}) northEast;

  const NaverMapCamera({required this.center, required this.zoom, required this.southWest, required this.northEast});
}

class NaverMarkerViewState {
  final String id;
  final double latitude;
  final double longitude;
  final String? label;
  final Color backgroundColor;
  final Color borderColor;

  const NaverMarkerViewState({
    required this.id,
    required this.latitude,
    required this.longitude,
    this.label,
    this.backgroundColor = StateColor.white,
    this.borderColor = StateColor.white,
  });

  @override
  bool operator ==(Object other) =>
      other is NaverMarkerViewState &&
      other.id == id &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.label == label &&
      other.backgroundColor == backgroundColor &&
      other.borderColor == borderColor;

  @override
  int get hashCode => Object.hash(id, latitude, longitude, label, backgroundColor, borderColor);
}
