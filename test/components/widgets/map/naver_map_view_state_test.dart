import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/components/components.dart';

const _markers = [
  NaverMarkerViewState(id: 'a1', latitude: 37.5, longitude: 127.0),
  NaverMarkerViewState(id: 'a2', latitude: 37.6, longitude: 127.1),
];

NaverMapViewState _viewState({String? selectedMarkerId, EdgeInsets coveredPadding = EdgeInsets.zero}) => NaverMapViewState(
      clientId: 'client',
      webServiceUrl: 'https://example.com',
      cameraLocation: (latitude: 37.5, longitude: 127.0),
      markers: _markers,
      selectedMarkerId: selectedMarkerId,
      coveredPadding: coveredPadding,
    );

void main() {
  group('selectedMarker', () {
    test('선택한 id의 마커를 돌려준다', () {
      expect(_viewState(selectedMarkerId: 'a2').selectedMarker, _markers[1]);
    });

    test('선택이 없거나 목록에 없는 id면 null이다', () {
      expect(_viewState().selectedMarker, isNull);
      expect(_viewState(selectedMarkerId: 'unknown').selectedMarker, isNull);
    });
  });

  group('focusRequest', () {
    test('선택이 없으면 null이다', () {
      expect(_viewState().focusRequest, isNull);
    });

    test('선택한 id와 가려진 여백이 같으면 같은 요청이다', () {
      const padding = EdgeInsets.only(bottom: 140);

      expect(_viewState(selectedMarkerId: 'a1', coveredPadding: padding).focusRequest, _viewState(selectedMarkerId: 'a1', coveredPadding: padding).focusRequest);
    });

    test('선택한 id나 가려진 여백이 바뀌면 다른 요청이다', () {
      final request = _viewState(selectedMarkerId: 'a1').focusRequest;

      expect(_viewState(selectedMarkerId: 'a2').focusRequest, isNot(request));
      expect(_viewState(selectedMarkerId: 'a1', coveredPadding: const EdgeInsets.only(bottom: 140)).focusRequest, isNot(request));
    });
  });

  group('NaverMapFocusRequest.pivot', () {
    const size = Size(400, 800);

    NaverMapFocusRequest request(EdgeInsets padding) => NaverMapFocusRequest(markerId: 'a1', coveredPadding: padding);

    test('가려진 여백이 없으면 화면 정가운데다', () {
      expect(request(EdgeInsets.zero).pivot(size), (x: 0.5, y: 0.5));
    });

    test('아래가 가려지면 남은 영역의 가운데로 올라간다', () {
      expect(request(const EdgeInsets.only(bottom: 160)).pivot(size), (x: 0.5, y: 0.4));
    });

    test('왼쪽·위가 가려지면 남은 영역의 가운데로 옮겨진다', () {
      expect(request(const EdgeInsets.only(left: 100, top: 200)).pivot(size), (x: 0.625, y: 0.625));
    });

    test('지도 크기가 없으면 화면 정가운데다', () {
      expect(request(const EdgeInsets.only(bottom: 160)).pivot(Size.zero), (x: 0.5, y: 0.5));
    });

    test('가려진 여백이 지도보다 크면 0~1 안으로 자른다', () {
      expect(request(const EdgeInsets.only(top: 2000)).pivot(size), (x: 0.5, y: 1.0));
    });
  });
}
