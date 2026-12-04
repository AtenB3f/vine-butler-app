// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $splashRoute,
  $mainShellRouteData,
  $findPropertyRoute,
  $applyPropertyRoute,
  $applyPropertyAddressRoute,
  $applyPropertyOwnerRoute,
  $applyPropertyExtraRoute,
  $propertyDetailRoute,
  $editPropertyRoute,
  $editPropertyAddressRoute,
  $propertyWriteRoute,
  $propertyPostRoute,
];

RouteBase get $splashRoute => GoRouteData.$route(
  path: '/splash',
  hasOverriddenOnExit: false,
  factory: $SplashRoute._fromState,
);

mixin $SplashRoute on GoRouteData {
  static SplashRoute _fromState(GoRouterState state) => const SplashRoute();

  @override
  String get location => GoRouteData.$location('/splash');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $mainShellRouteData => StatefulShellRouteData.$route(
  navigatorContainerBuilder: MainShellRouteData.$navigatorContainerBuilder,
  factory: $MainShellRouteDataExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/property',
          hasOverriddenOnExit: false,
          factory: $PropertyListRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/home',
          hasOverriddenOnExit: false,
          factory: $HomeRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/map',
          hasOverriddenOnExit: false,
          factory: $MapRoute._fromState,
        ),
      ],
    ),
  ],
);

extension $MainShellRouteDataExtension on MainShellRouteData {
  static MainShellRouteData _fromState(GoRouterState state) =>
      const MainShellRouteData();
}

mixin $PropertyListRoute on GoRouteData {
  static PropertyListRoute _fromState(GoRouterState state) =>
      const PropertyListRoute();

  @override
  String get location => GoRouteData.$location('/property');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $HomeRoute on GoRouteData {
  static HomeRoute _fromState(GoRouterState state) => const HomeRoute();

  @override
  String get location => GoRouteData.$location('/home');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $MapRoute on GoRouteData {
  static MapRoute _fromState(GoRouterState state) => const MapRoute();

  @override
  String get location => GoRouteData.$location('/map');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $findPropertyRoute => GoRouteData.$route(
  path: '/find-property',
  hasOverriddenOnExit: false,
  factory: $FindPropertyRoute._fromState,
);

mixin $FindPropertyRoute on GoRouteData {
  static FindPropertyRoute _fromState(GoRouterState state) =>
      const FindPropertyRoute();

  @override
  String get location => GoRouteData.$location('/find-property');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $applyPropertyRoute => GoRouteData.$route(
  path: '/apply-property',
  hasOverriddenOnExit: false,
  factory: $ApplyPropertyRoute._fromState,
);

mixin $ApplyPropertyRoute on GoRouteData {
  static ApplyPropertyRoute _fromState(GoRouterState state) =>
      const ApplyPropertyRoute();

  @override
  String get location => GoRouteData.$location('/apply-property');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $applyPropertyAddressRoute => GoRouteData.$route(
  path: '/apply-property/address',
  hasOverriddenOnExit: false,
  factory: $ApplyPropertyAddressRoute._fromState,
);

mixin $ApplyPropertyAddressRoute on GoRouteData {
  static ApplyPropertyAddressRoute _fromState(GoRouterState state) =>
      const ApplyPropertyAddressRoute();

  @override
  String get location => GoRouteData.$location('/apply-property/address');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $applyPropertyOwnerRoute => GoRouteData.$route(
  path: '/apply-property/owner',
  hasOverriddenOnExit: false,
  factory: $ApplyPropertyOwnerRoute._fromState,
);

mixin $ApplyPropertyOwnerRoute on GoRouteData {
  static ApplyPropertyOwnerRoute _fromState(GoRouterState state) =>
      const ApplyPropertyOwnerRoute();

  @override
  String get location => GoRouteData.$location('/apply-property/owner');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $applyPropertyExtraRoute => GoRouteData.$route(
  path: '/apply-property/extra',
  hasOverriddenOnExit: false,
  factory: $ApplyPropertyExtraRoute._fromState,
);

mixin $ApplyPropertyExtraRoute on GoRouteData {
  static ApplyPropertyExtraRoute _fromState(GoRouterState state) =>
      const ApplyPropertyExtraRoute();

  @override
  String get location => GoRouteData.$location('/apply-property/extra');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $propertyDetailRoute => GoRouteData.$route(
  path: '/property/:id',
  hasOverriddenOnExit: false,
  factory: $PropertyDetailRoute._fromState,
);

mixin $PropertyDetailRoute on GoRouteData {
  static PropertyDetailRoute _fromState(GoRouterState state) =>
      PropertyDetailRoute(id: state.pathParameters['id']!);

  PropertyDetailRoute get _self => this as PropertyDetailRoute;

  @override
  String get location =>
      GoRouteData.$location('/property/${Uri.encodeComponent(_self.id)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $editPropertyRoute => GoRouteData.$route(
  path: '/property/:id/edit',
  hasOverriddenOnExit: false,
  factory: $EditPropertyRoute._fromState,
);

mixin $EditPropertyRoute on GoRouteData {
  static EditPropertyRoute _fromState(GoRouterState state) =>
      EditPropertyRoute(id: state.pathParameters['id']!);

  EditPropertyRoute get _self => this as EditPropertyRoute;

  @override
  String get location =>
      GoRouteData.$location('/property/${Uri.encodeComponent(_self.id)}/edit');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $editPropertyAddressRoute => GoRouteData.$route(
  path: '/property/:id/edit/address',
  hasOverriddenOnExit: false,
  factory: $EditPropertyAddressRoute._fromState,
);

mixin $EditPropertyAddressRoute on GoRouteData {
  static EditPropertyAddressRoute _fromState(GoRouterState state) =>
      EditPropertyAddressRoute(id: state.pathParameters['id']!);

  EditPropertyAddressRoute get _self => this as EditPropertyAddressRoute;

  @override
  String get location => GoRouteData.$location(
    '/property/${Uri.encodeComponent(_self.id)}/edit/address',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $propertyWriteRoute => GoRouteData.$route(
  path: '/property/:id/write',
  hasOverriddenOnExit: false,
  factory: $PropertyWriteRoute._fromState,
);

mixin $PropertyWriteRoute on GoRouteData {
  static PropertyWriteRoute _fromState(GoRouterState state) =>
      PropertyWriteRoute(id: state.pathParameters['id']!);

  PropertyWriteRoute get _self => this as PropertyWriteRoute;

  @override
  String get location =>
      GoRouteData.$location('/property/${Uri.encodeComponent(_self.id)}/write');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $propertyPostRoute => GoRouteData.$route(
  path: '/property/:id/post',
  hasOverriddenOnExit: false,
  factory: $PropertyPostRoute._fromState,
);

mixin $PropertyPostRoute on GoRouteData {
  static PropertyPostRoute _fromState(GoRouterState state) =>
      PropertyPostRoute(id: state.pathParameters['id']!);

  PropertyPostRoute get _self => this as PropertyPostRoute;

  @override
  String get location =>
      GoRouteData.$location('/property/${Uri.encodeComponent(_self.id)}/post');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
