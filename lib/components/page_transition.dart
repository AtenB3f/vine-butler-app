import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppPageTransition {
  static const Duration pageDuration = Duration(milliseconds: 300);
  static const Duration fadeDuration = Duration(milliseconds: 200);

  static final PageTransitionsTheme theme = PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.iOS: const CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: const SlidePageTransitionsBuilder(),
      TargetPlatform.windows: const SlidePageTransitionsBuilder(),
      TargetPlatform.linux: const SlidePageTransitionsBuilder(),
    },
  );

  static Widget fade(Animation<double> animation, Widget child) {
    return FadeTransition(opacity: animation.drive(CurveTween(curve: Curves.easeOut)), child: child);
  }
}

class SlidePageTransitionsBuilder extends PageTransitionsBuilder {
  const SlidePageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppPageTransition.pageDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final position = animation.drive(
      Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutCubic)),
    );

    return SlideTransition(position: position, child: child);
  }
}
