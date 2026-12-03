import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/splash/presentation/view_state/splash_view_state.dart';
import 'package:vine_butler/features/splash/viewmodel/splash_vm.dart';

class SplashContent extends ConsumerWidget {
  const SplashContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(splashVMProvider.select((state) => state.status));

    return Center(
      child: _fadeIn(
        context,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppImages.splashLogo(),
            if (context.isDesktop && status != SplashStatus.update) ...[
              const SizedBox(height: 40),
              const SizedBox.square(
                dimension: 40,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: StateColor.dimmed, shape: BoxShape.circle),
                  child: Center(
                    child: AppLoadingSpinner(viewState: AppLoadingSpinnerViewState(size: AppLoadingSpinnerSize.small)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _fadeIn(BuildContext context, Widget child) {
    if (!context.isDesktop) { return child; }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
      child: child,
    );
  }
}
