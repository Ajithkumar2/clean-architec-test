// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AccountSettingsPage]
class AccountSettingsRoute extends PageRouteInfo<void> {
  const AccountSettingsRoute({List<PageRouteInfo>? children})
    : super(AccountSettingsRoute.name, initialChildren: children);

  static const String name = 'AccountSettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AccountSettingsPage();
    },
  );
}

/// generated route for
/// [AuthGatePage]
class AuthGateRoute extends PageRouteInfo<void> {
  const AuthGateRoute({List<PageRouteInfo>? children})
    : super(AuthGateRoute.name, initialChildren: children);

  static const String name = 'AuthGateRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AuthGatePage();
    },
  );
}

/// generated route for
/// [LoginPage]
class LoginRoute extends PageRouteInfo<void> {
  const LoginRoute({List<PageRouteInfo>? children})
    : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const LoginPage();
    },
  );
}

/// generated route for
/// [MealLibraryPage]
class MealLibraryRoute extends PageRouteInfo<void> {
  const MealLibraryRoute({List<PageRouteInfo>? children})
    : super(MealLibraryRoute.name, initialChildren: children);

  static const String name = 'MealLibraryRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const MealLibraryPage();
    },
  );
}

/// generated route for
/// [SharedPlansPage]
class SharedPlansRoute extends PageRouteInfo<void> {
  const SharedPlansRoute({List<PageRouteInfo>? children})
    : super(SharedPlansRoute.name, initialChildren: children);

  static const String name = 'SharedPlansRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SharedPlansPage();
    },
  );
}

/// generated route for
/// [WeeklyMealPlannerPage]
class WeeklyMealPlannerRoute extends PageRouteInfo<WeeklyMealPlannerRouteArgs> {
  WeeklyMealPlannerRoute({
    Key? key,
    bool showAppBar = false,
    List<PageRouteInfo>? children,
  }) : super(
         WeeklyMealPlannerRoute.name,
         args: WeeklyMealPlannerRouteArgs(key: key, showAppBar: showAppBar),
         initialChildren: children,
       );

  static const String name = 'WeeklyMealPlannerRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<WeeklyMealPlannerRouteArgs>(
        orElse: () => const WeeklyMealPlannerRouteArgs(),
      );
      return WeeklyMealPlannerPage(key: args.key, showAppBar: args.showAppBar);
    },
  );
}

class WeeklyMealPlannerRouteArgs {
  const WeeklyMealPlannerRouteArgs({this.key, this.showAppBar = false});

  final Key? key;

  final bool showAppBar;

  @override
  String toString() {
    return 'WeeklyMealPlannerRouteArgs{key: $key, showAppBar: $showAppBar}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! WeeklyMealPlannerRouteArgs) return false;
    return key == other.key && showAppBar == other.showAppBar;
  }

  @override
  int get hashCode => key.hashCode ^ showAppBar.hashCode;
}
