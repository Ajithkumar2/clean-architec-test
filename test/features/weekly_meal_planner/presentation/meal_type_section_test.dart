import 'package:cchelper/core/failures.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/entities/day_menu.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/entities/meal.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/entities/meal_type.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/entities/suggested_meal.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/repositories/meal_planner_repository.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/delete_meal_usecase.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/get_week_menu_usecase.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/update_meal_usecase.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/bloc/week_menu_bloc.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/bloc/week_menu_event.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/bloc/week_menu_state.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/widgets/meal_type_section.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepo implements MealPlannerRepository {
  final List<Meal> savedMeals = [];

  @override
  Future<Either<Failure, Map<DateTime, DayMenu>>> getWeekMenu(DateTime weekStart) async {
    return const Right({});
  }

  @override
  Future<Either<Failure, Meal>> updateMeal(Meal meal) async {
    savedMeals.add(meal);
    return Right(meal);
  }

  @override
  Future<Either<Failure, void>> deleteMeal(String mealId) async {
    return const Right(null);
  }

  @override
  Stream<Either<Failure, Map<DateTime, DayMenu>>> watchWeekMenu(DateTime weekStart) =>
      const Stream.empty();

  @override
  Future<Either<Failure, List<Meal>>> getAllUserMeals() async => const Right([]);

  @override
  Future<Either<Failure, List<SuggestedMeal>>> getSuggestedMeals() async =>
      const Right([]);

  @override
  Future<Either<Failure, Meal>> addSuggestedMealToPlan(
    SuggestedMeal suggestedMeal,
    DateTime date,
  ) async =>
      Left(ServerFailure());
}

void main() {
  late _FakeRepo fakeRepo;
  late WeekMenuBloc bloc;
  final date = DateTime(2026, 9, 14);

  setUp(() {
    fakeRepo = _FakeRepo();
    bloc = WeekMenuBloc(
      getWeekMenuUseCase: GetWeekMenuUseCase(fakeRepo),
      updateMealUseCase: UpdateMealUseCase(fakeRepo),
      deleteMealUseCase: DeleteMealUseCase(fakeRepo),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  Widget buildSubject() {
    return MaterialApp(
      home: BlocProvider.value(
        value: bloc,
        child: Scaffold(
          body: BlocBuilder<WeekMenuBloc, WeekMenuState>(
            builder: (context, state) {
              final meals = state.weeklyMenus[date]?.breakfastMeals ?? const [];
              return SingleChildScrollView(
                child: MealTypeSection(
                  mealType: MealType.breakfast,
                  meals: meals,
                  date: date,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  testWidgets('canceling add meal dialog without entering text does not add a meal', (tester) async {
    bloc.add(LoadWeekMenuEvent(weekStart: date));
    await tester.pumpAndSettle();

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('No breakfast planned'), findsOneWidget);

    await tester.tap(find.text('Add Breakfast'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(fakeRepo.savedMeals, isEmpty);
    expect(find.text('No breakfast planned'), findsOneWidget);
  });

  testWidgets('saving empty meal name shows validation error and does not add a meal', (tester) async {
    bloc.add(LoadWeekMenuEvent(weekStart: date));
    await tester.pumpAndSettle();

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Breakfast'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Meal name cannot be empty'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(fakeRepo.savedMeals, isEmpty);
  });

  testWidgets('entering meal name and saving adds the meal to the list', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Breakfast'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Meal Name'), 'Oatmeal');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.pump();

    expect(find.byType(AlertDialog), findsNothing);
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    expect(fakeRepo.savedMeals.length, 1);
    expect(fakeRepo.savedMeals.first.name, 'Oatmeal');
    expect(bloc.state.weeklyMenus[date]?.breakfastMeals.length, 1);
    expect(find.text('Oatmeal'), findsOneWidget);
  });
}
