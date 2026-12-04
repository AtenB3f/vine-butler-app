import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/core/di/providers.dart';
import 'package:vine_butler/domain/repository/app_settings_repository.dart';

final initialAppStateProvider = Provider<AppState>((ref) => const AppState());

final appStateProvider = NotifierProvider<AppStateNotifier, AppState>(AppStateNotifier.new);

class AppState {
  /// 데스크톱 사이드 영역 최소 너비
  static const double minWindowSideWidth = 360;

  final double windowSideWidth;

  const AppState({this.windowSideWidth = minWindowSideWidth});

  AppState copyWith({double? windowSideWidth}) {
    return AppState(windowSideWidth: windowSideWidth ?? this.windowSideWidth);
  }
}

sealed class AppStateAction {
  const AppStateAction();

  const factory AppStateAction.windowSideWidth(double width) = _WindowSideWidth;
  const factory AppStateAction.saveWindowSideWidth() = _SaveWindowSideWidth;
}

class _WindowSideWidth extends AppStateAction {
  final double width;

  const _WindowSideWidth(this.width);
}

class _SaveWindowSideWidth extends AppStateAction {
  const _SaveWindowSideWidth();
}

class AppStateNotifier extends Notifier<AppState> {
  late final AppSettingsRepository _settings = ref.read(appSettingsRepositoryProvider);

  @override
  AppState build() => ref.read(initialAppStateProvider);

  void action(AppStateAction action) {
    switch (action) {
      case _WindowSideWidth(:final width):
        state = state.copyWith(windowSideWidth: width);

      case _SaveWindowSideWidth():
        _settings.saveWindowSideWidth(state.windowSideWidth);
    }
  }
}
