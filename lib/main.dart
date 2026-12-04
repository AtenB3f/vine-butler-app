import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:velopack_flutter/velopack_flutter.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/components/desktop_frame.dart';
import 'package:vine_butler/components/widgets/tab/desktop_tab_type.dart';
import 'package:vine_butler/core/di/providers.dart';
import 'package:vine_butler/core/network/api_env.dart';
import 'package:vine_butler/core/router/app_router.dart';
import 'package:vine_butler/core/shared/app_manager.dart';
import 'package:vine_butler/core/shared/app_state.dart';
import 'package:vine_butler/features/property_list/viewmodel/property_list_vm.dart';
import 'package:vine_butler/features/splash/presentation/screens/launch_screen.dart';
import 'package:vine_butler/shared/utils/config.dart';
import 'package:window_manager/window_manager.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows) { await _setUpWindowsUpdate(args); }

  if (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS) {
    await FlutterNaverMap().init(
      clientId: ApiEnv.naverMapsClientId,
      onAuthFailed: (exception) {
        if (kDebugMode) { debugPrint('[MAP] auth failed ${exception.code} ${exception.message}'); }
      },
    );
    AppManager.shared.mapImagesReady = NativeMap.prepareImages(WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio);
  }

  if (Platform.isWindows) { await _setUpWindowsWindow(); }

  final supportDirectory = await getApplicationSupportDirectory();
  final imageDirectory = Directory('${supportDirectory.path}${Platform.pathSeparator}property_images');

  final settingsContainer = ProviderContainer();
  final windowSideWidth = await settingsContainer.read(appSettingsRepositoryProvider).windowSideWidth();

  settingsContainer.dispose();

  final container = ProviderContainer(
    overrides: [
      imageDirectoryProvider.overrideWithValue(imageDirectory),
      initialAppStateProvider.overrideWithValue(AppState(windowSideWidth: windowSideWidth ?? AppState.minWindowSideWidth)),
    ],
  );

  if (Platform.isIOS || Platform.isAndroid) { LaunchScreen.hold(); }

  runApp(UncontrolledProviderScope(container: container, child: const VineButlerApp()));
  _preloadPropertyList(container);
}

/// Windows 창 설정
///
/// - OS 타이틀바를 숨기고 `DesktopFrame` 상단 AppBar로 대신함
/// - 최소 사이즈 800×500 (macOS는 `MainFlutterWindow.swift`에서 지정)
Future<void> _setUpWindowsWindow() async {
  await windowManager.ensureInitialized();

  const options = WindowOptions(titleBarStyle: TitleBarStyle.hidden, minimumSize: Size(800, 500));

  await windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.show();
    await windowManager.focus();
  });
}

/// Windows 자동 업데이트(Velopack) 설정
///
/// - 설치·업데이트·제거 때 Velopack이 아래 인자로 앱을 실행하면 바로 종료
///   - `--veloapp-install`, `--veloapp-updated`, `--veloapp-obsolete`, `--veloapp-uninstall`
/// - vpk로 패킹한 release에서만 동작 (debug에서 호출하면 예외)
Future<void> _setUpWindowsUpdate(List<String> args) async {
  if (args.any((arg) => arg.startsWith('--veloapp-'))) { exit(0); }

  if (!kReleaseMode || AppConfig.windowsUpdateUrl.isEmpty) { return; }

  try {
    await initializeVelopack(url: AppConfig.windowsUpdateUrl);
  } catch (error) {
    if (kDebugMode) { debugPrint('[UPDATE] velopack init failed $error'); }
  }
}

/// 매물 목록 미리 불러오기
///
/// - 첫 DB 접근(백그라운드 isolate 생성·DB 열기)이 매물 탭을 처음 누르는 순간에 몰리지 않도록 앱 시작 직후 뒷단에서 시작
/// - 지도 탭 VM은 만들면 위치 권한 창이 먼저 뜨므로 미리 만들지 않음
void _preloadPropertyList(ProviderContainer container) => container.read(propertyListVMProvider);

class VineButlerApp extends StatelessWidget {
  const VineButlerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      theme: ThemeData(
        fontFamily: 'Pretendard',
        colorScheme: ColorScheme.fromSeed(seedColor: MainColor.medium, primary: MainColor.medium),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: MainColor.medium,
          selectionColor: MainColor.light,
          selectionHandleColor: MainColor.medium,
        ),
        datePickerTheme: AppPickerTheme.date,
        pageTransitionsTheme: AppPageTransition.theme,
      ),
      routerConfig: appRouter,
      builder: (context, child) {
        if (!context.isDesktop || child == null) { return child ?? const SizedBox.shrink(); }

        return _DesktopRouterFrame(child: child);
      },
    );
  }
}

/// 현재 경로에 맞춰 데스크톱 탭 선택 상태를 갱신하는 틀
///
/// - 라우터가 build 중에 변경 알림을 보내므로 다음 프레임에 다시 그림
class _DesktopRouterFrame extends StatefulWidget {
  const _DesktopRouterFrame({required this.child});

  final Widget child;

  @override
  State<_DesktopRouterFrame> createState() => _DesktopRouterFrameState();
}

class _DesktopRouterFrameState extends State<_DesktopRouterFrame> {
  @override
  void initState() {
    super.initState();
    appRouter.routerDelegate.addListener(_onRouteChanged);
  }

  @override
  void dispose() {
    appRouter.routerDelegate.removeListener(_onRouteChanged);
    super.dispose();
  }

  void _onRouteChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) { setState(() {}); }
    });
  }

  @override
  Widget build(BuildContext context) {
    final configuration = appRouter.routerDelegate.currentConfiguration;

    if (configuration.isEmpty) { return widget.child; }
    if (configuration.uri.path == const SplashRoute().location) { return _splashFrame(); }

    return DesktopFrame(
      currentTab: _currentDesktopTab(),
      onTabTap: (tab) => appRouter.go(_desktopTabLocation(tab)),
      child: widget.child,
    );
  }

  /// 스플래시 화면 틀 (Windows 창 버튼 포함)
  Widget _splashFrame() {
    if (!Platform.isWindows) { return widget.child; }

    return Stack(
      children: [
        Positioned.fill(child: widget.child),
        const Positioned(
          left: 0,
          top: 0,
          right: 0,
          height: 28,
          child: WindowCaption(backgroundColor: Colors.transparent, brightness: Brightness.dark),
        ),
      ],
    );
  }

  DesktopTabType? _currentDesktopTab() {
    final path = appRouter.routerDelegate.currentConfiguration.uri.path;

    if (path.startsWith(const PropertyListRoute().location)) { return DesktopTabType.property; }
    if (path.startsWith(const FindPropertyRoute().location)) { return DesktopTabType.property; }
    if (path.startsWith(const MapRoute().location)) { return DesktopTabType.map; }
    if (path.startsWith(const ApplyPropertyRoute().location)) { return DesktopTabType.register; }

    return null;
  }

  String _desktopTabLocation(DesktopTabType tab) {
    switch (tab) {
      case DesktopTabType.property:
        return const PropertyListRoute().location;

      case DesktopTabType.map:
        return const MapRoute().location;

      case DesktopTabType.register:
        return const ApplyPropertyRoute().location;
    }
  }
}
