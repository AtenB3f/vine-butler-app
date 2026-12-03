import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/home/viewmodel/home_vm.dart';
import 'package:vine_butler/features/home/presentation/screens/home_content.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.handleEvent(
      homeVMProvider.select((state) => state.navigateTo),
      consume: () => ref.read(homeVMProvider.notifier).action(const HomeAction.navigate()),
      onEvent: (location) => context.push(location),
    );

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 40,
      children: [
        const AppBndNormal(),
        if (context.isMobile) const Expanded(child: HomeContent()) else const HomeContent(),
      ],
    );
  }
}
