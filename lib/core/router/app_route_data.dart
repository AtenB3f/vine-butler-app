import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/page_transition.dart';

abstract class AppRouteData extends GoRouteData {
  const AppRouteData();

  static Page<void> page(GoRouterState state, Widget child) {
    return MaterialPage<void>(
      key: state.pageKey,
      name: state.name ?? state.path,
      arguments: _arguments(state),
      restorationId: state.pageKey.value,
      child: child,
    );
  }

  static Page<void> fadePage(GoRouterState state, Widget child) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      name: state.name ?? state.path,
      arguments: _arguments(state),
      restorationId: state.pageKey.value,
      transitionDuration: AppPageTransition.fadeDuration,
      reverseTransitionDuration: AppPageTransition.fadeDuration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) => AppPageTransition.fade(animation, child),
      child: child,
    );
  }

  static Map<String, String> _arguments(GoRouterState state) => <String, String>{...state.pathParameters, ...state.uri.queryParameters};

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => page(state, build(context, state));
}
