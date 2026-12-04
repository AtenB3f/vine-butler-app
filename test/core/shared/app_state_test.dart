import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/core/di/providers.dart';
import 'package:vine_butler/core/shared/app_state.dart';
import 'package:vine_butler/domain/model/address.dart';
import 'package:vine_butler/domain/model/owner.dart';
import 'package:vine_butler/domain/model/property.dart';
import 'package:vine_butler/domain/model/property_deal.dart';
import 'package:vine_butler/domain/property_type.dart';
import 'package:vine_butler/domain/repository/location_repository.dart';
import 'package:vine_butler/components/widgets/layout/desktop_split_view.dart';
import 'package:vine_butler/domain/repository/app_settings_repository.dart';
import 'package:vine_butler/features/map/presentation/screens/map_screen.dart';
import 'package:vine_butler/features/property_detail/presentation/screens/property_detail_screen.dart';
import 'package:vine_butler/features/property_list/presentation/screens/property_list_screen.dart';
import 'package:vine_butler/features/property_list/viewmodel/property_list_vm.dart';
import 'package:vine_butler/features/map/viewmodel/map_vm.dart';

import '../../helpers/fakes/fake_property_repository.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('Pretendard');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/Pretendard-$weight.otf'));
  }
  await loader.load();
}

Property _property(String id, String detail) {
  return Property(
    id: id,
    owner: const Owner(name: '홍길동', phone: '010-1234-5678'),
    propertyType: PropertyType.apartment,
    deal: const PropertyDeal(transactionType: PropertyTransactionType.rent, price: 10000000, monthlyRent: 500000),
    address: Address(
      zipCode: '06236',
      roadAddress: '서울 강남구 테헤란로 1',
      lotAddress: '서울특별시 강남구 역삼동 1-1',
      sido: '서울특별시',
      sigungu: '강남구',
      dongMyeon: '역삼동',
      detailAddress: detail,
      latitude: 37.5006,
      longitude: 127.0364,
    ),
    updatedAt: DateTime(2020),
  );
}

class _FakeLocationRepository implements LocationRepository {
  @override
  Future<({double latitude, double longitude})?> current() async => null;

  @override
  Future<bool> isPermanentlyDenied() async => false;

  @override
  Future<void> openSettings() async {}
}

class _FakeAppSettingsRepository implements AppSettingsRepository {
  final double? stored;
  final List<double> saved = [];

  _FakeAppSettingsRepository(this.stored);

  @override
  Future<double?> windowSideWidth() async => stored;

  @override
  Future<void> saveWindowSideWidth(double width) async => saved.add(width);
}

void main() {
  setUpAll(_loadFonts);

  final handle = find.byWidgetPredicate((widget) => widget is MouseRegion && widget.cursor == SystemMouseCursors.resizeLeftRight);

  double sideWidth(WidgetTester tester) => tester.widget<DesktopSplitView>(find.byType(DesktopSplitView)).viewState.sideWidth;

  Future<List<Override>> setUpSettings(_FakeAppSettingsRepository settings) async {
    return [
      appSettingsRepositoryProvider.overrideWithValue(settings),
      initialAppStateProvider.overrideWithValue(AppState(windowSideWidth: await settings.windowSideWidth() ?? AppState.minWindowSideWidth)),
    ];
  }

  Future<({ValueNotifier<Widget> page, ProviderContainer container, void Function() emit})> pumpApp(WidgetTester tester, _FakeAppSettingsRepository settings) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = FakePropertyRepository();
    final properties = [_property('a', '101호'), _property('b', '202호')];
    repository.property = properties.first;
    final page = ValueNotifier<Widget>(const PropertyListScreen());
    final overrides = await setUpSettings(settings);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...overrides,
          propertyRepositoryProvider.overrideWithValue(repository),
          locationRepositoryProvider.overrideWithValue(_FakeLocationRepository()),
          imageDirectoryProvider.overrideWithValue(Directory('images')),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(fontFamily: 'Pretendard'),
          home: Scaffold(body: ValueListenableBuilder<Widget>(valueListenable: page, builder: (_, child, _) => child)),
        ),
      ),
    );
    await tester.runAsync(() async {
      repository.controller.add(properties);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    return (page: page, container: ProviderScope.containerOf(tester.element(find.byType(Scaffold).first)), emit: () => repository.controller.add(properties));
  }

  Future<void> settle(WidgetTester tester, [Future<void> Function()? body]) async {
    await tester.runAsync(() async {
      await body?.call();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('저장된 너비로 시작하고 드래그한 너비를 화면끼리 공유하며 드래그가 끝날 때 한 번 저장한다', (tester) async {
    final settings = _FakeAppSettingsRepository(400);
    final app = await pumpApp(tester, settings);

    await settle(tester, () async => app.container.read(propertyListVMProvider.notifier).action(const PropertyListAction.selectItem('a')));
    expect(sideWidth(tester), 400);

    await tester.drag(handle, const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(sideWidth(tester), 520);
    expect(settings.saved, [520]);

    app.page.value = const MapScreen();
    await settle(tester);
    await settle(tester, () async => app.emit());
    await settle(tester, () async => app.container.read(mapVMProvider.notifier).action(const MapAction.select('a')));
    expect(sideWidth(tester), 520);

    await tester.drag(handle, const Offset(80, 0));
    await tester.pumpAndSettle();
    expect(sideWidth(tester), 440);
    expect(settings.saved, [520, 440]);

    app.page.value = const PropertyDetailScreen(id: 'a');
    await settle(tester);
    expect(sideWidth(tester), 440);

    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('저장된 너비가 없으면 최소 너비 360으로 시작한다', (tester) async {
    final settings = _FakeAppSettingsRepository(null);
    final app = await pumpApp(tester, settings);

    await settle(tester, () async => app.container.read(propertyListVMProvider.notifier).action(const PropertyListAction.selectItem('a')));
    expect(sideWidth(tester), 360);
    expect(settings.saved, isEmpty);

    debugDefaultTargetPlatformOverride = null;
  });
}
