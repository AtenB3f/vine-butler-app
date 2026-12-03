import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/core/router/app_router.dart';
import 'package:vine_butler/features/home/presentation/view_state/home_view_state.dart';

final homeVMProvider = NotifierProvider<HomeVM, HomeViewState>(HomeVM.new);

sealed class HomeAction {
  const HomeAction();

  const factory HomeAction.navigate([String? path]) = _Navigate;
  const factory HomeAction.find() = _Find;
  const factory HomeAction.apply() = _Apply;
}

class _Navigate extends HomeAction {
  final String? path;

  const _Navigate([this.path]);
}

class _Find extends HomeAction {
  const _Find();
}

class _Apply extends HomeAction {
  const _Apply();
}

class HomeVM extends Notifier<HomeViewState> {
  @override
  HomeViewState build() => HomeViewState();

  void action(HomeAction action) {
    switch (action) {
      case _Navigate(:final path):
        _navigate(path);

      case _Find():
        _navigate(const FindPropertyRoute().location);

      case _Apply():
        _navigate(const ApplyPropertyRoute().location);
    }
  }

  void _navigate(String? path) {
    state = HomeViewState(navigateTo: path);
  }
}
