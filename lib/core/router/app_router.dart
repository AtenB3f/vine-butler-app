import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/main_shell.dart';
import 'package:vine_butler/components/fade_navigation.dart';
import 'package:vine_butler/components/responsive.dart';
import 'package:vine_butler/core/router/app_route_data.dart';
import 'package:vine_butler/features/apply_property/address/presentation/screens/apply_property_address_screen.dart';
import 'package:vine_butler/features/apply_property/extra/presentation/screens/apply_property_extra_screen.dart';
import 'package:vine_butler/features/apply_property/owner/presentation/screens/apply_property_owner_screen.dart';
import 'package:vine_butler/features/apply_property/presentation/screens/apply_property_desktop_screen.dart';
import 'package:vine_butler/features/apply_property/presentation/screens/apply_property_mobile_screen.dart';
import 'package:vine_butler/features/edit_property/address/presentation/screens/edit_property_address_screen.dart';
import 'package:vine_butler/features/edit_property/basic/presentation/screens/edit_property_basic_screen.dart';
import 'package:vine_butler/features/find_property/presentation/screens/find_property_screen.dart';
import 'package:vine_butler/features/home/presentation/screens/home_screen.dart';
import 'package:vine_butler/features/map/presentation/screens/map_screen.dart';
import 'package:vine_butler/features/property_detail/presentation/screens/property_detail_screen.dart';
import 'package:vine_butler/features/property_list/presentation/screens/property_list_screen.dart';
import 'package:vine_butler/features/property_write/presentation/view_state/property_write_view_state.dart';
import 'package:vine_butler/features/property_write/presentation/screens/property_write_screen.dart';
import 'package:vine_butler/features/splash/presentation/screens/splash_screen.dart';

part 'app_router.g.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: const SplashRoute().location,
  routes: $appRoutes,
);

@TypedGoRoute<SplashRoute>(path: '/splash')
class SplashRoute extends AppRouteData with $SplashRoute {
  const SplashRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const SplashScreen();
}

@TypedStatefulShellRoute<MainShellRouteData>(
  branches: <TypedStatefulShellBranch<StatefulShellBranchData>>[
    TypedStatefulShellBranch<PropertyBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<PropertyListRoute>(path: '/property'),
      ],
    ),
    TypedStatefulShellBranch<HomeBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<HomeRoute>(path: '/home'),
      ],
    ),
    TypedStatefulShellBranch<MapBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<MapRoute>(path: '/map'),
      ],
    ),
  ],
)
class MainShellRouteData extends StatefulShellRouteData {
  const MainShellRouteData();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return MainShell(navigationShell: navigationShell);
  }

  @override
  Page<void> pageBuilder(BuildContext context, GoRouterState state, StatefulNavigationShell navigationShell) {
    return AppRouteData.fadePage(state, builder(context, state, navigationShell));
  }

  static Widget $navigatorContainerBuilder(
    BuildContext context,
    StatefulNavigationShell navigationShell,
    List<Widget> children,
  ) {
    final mapIndex = navigationShell.route.branches.indexWhere(
      (branch) => branch.routes.any((route) => route is GoRoute && route.path == const MapRoute().location),
    );

    return FadeNavigation(currentIndex: navigationShell.currentIndex, instantIndexes: {mapIndex}, children: children);
  }
}

class PropertyBranchData extends StatefulShellBranchData {
  const PropertyBranchData();
}

class HomeBranchData extends StatefulShellBranchData {
  const HomeBranchData();
}

class MapBranchData extends StatefulShellBranchData {
  const MapBranchData();
}

class PropertyListRoute extends AppRouteData with $PropertyListRoute {
  const PropertyListRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const PropertyListScreen();
}

class HomeRoute extends AppRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const HomeScreen();
}

class MapRoute extends AppRouteData with $MapRoute {
  const MapRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const MapScreen();
}

@TypedGoRoute<FindPropertyRoute>(path: '/find-property')
class FindPropertyRoute extends AppRouteData with $FindPropertyRoute {
  const FindPropertyRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const FindPropertyScreen();
}

@TypedGoRoute<ApplyPropertyRoute>(path: '/apply-property')
class ApplyPropertyRoute extends AppRouteData with $ApplyPropertyRoute {
  const ApplyPropertyRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => context.isDesktop ? const ApplyPropertyDesktopScreen() : const ApplyPropertyMobileScreen();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    if (!context.isDesktop) { return super.buildPage(context, state); }

    return AppRouteData.fadePage(state, build(context, state));
  }
}

@TypedGoRoute<ApplyPropertyAddressRoute>(path: '/apply-property/address')
class ApplyPropertyAddressRoute extends AppRouteData with $ApplyPropertyAddressRoute {
  const ApplyPropertyAddressRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const ApplyPropertyAddressScreen();
}

@TypedGoRoute<ApplyPropertyOwnerRoute>(path: '/apply-property/owner')
class ApplyPropertyOwnerRoute extends AppRouteData with $ApplyPropertyOwnerRoute {
  const ApplyPropertyOwnerRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const ApplyPropertyOwnerScreen();
}

@TypedGoRoute<ApplyPropertyExtraRoute>(path: '/apply-property/extra')
class ApplyPropertyExtraRoute extends AppRouteData with $ApplyPropertyExtraRoute {
  const ApplyPropertyExtraRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const ApplyPropertyExtraScreen();
}

@TypedGoRoute<PropertyDetailRoute>(path: '/property/:id')
class PropertyDetailRoute extends AppRouteData with $PropertyDetailRoute {
  const PropertyDetailRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => PropertyDetailScreen(id: id);
}

@TypedGoRoute<EditPropertyRoute>(path: '/property/:id/edit')
class EditPropertyRoute extends AppRouteData with $EditPropertyRoute {
  const EditPropertyRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => EditPropertyBasicScreen(id: id);
}

@TypedGoRoute<EditPropertyAddressRoute>(path: '/property/:id/edit/address')
class EditPropertyAddressRoute extends AppRouteData with $EditPropertyAddressRoute {
  const EditPropertyAddressRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => EditPropertyAddressScreen(id: id);
}

@TypedGoRoute<PropertyWriteRoute>(path: '/property/:id/write')
class PropertyWriteRoute extends AppRouteData with $PropertyWriteRoute {
  const PropertyWriteRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => PropertyWriteScreen(id: id, source: PostSource.generate);
}

@TypedGoRoute<PropertyPostRoute>(path: '/property/:id/post')
class PropertyPostRoute extends AppRouteData with $PropertyPostRoute {
  const PropertyPostRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => PropertyWriteScreen(id: id, source: PostSource.db);
}
