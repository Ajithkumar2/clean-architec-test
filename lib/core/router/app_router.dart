import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:cchelper/features/auth/presentation/pages/login_page.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/pages/account_settings_page.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/pages/meal_library_page.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/pages/shared_plans_page.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/pages/weekly_meal_planner_page.dart';
import 'package:cchelper/main.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(page: AuthGateRoute.page, initial: true),
        AutoRoute(page: LoginRoute.page),
        AutoRoute(page: WeeklyMealPlannerRoute.page),
        AutoRoute(page: MealLibraryRoute.page),
        AutoRoute(page: SharedPlansRoute.page),
        AutoRoute(page: AccountSettingsRoute.page),
      ];
}
