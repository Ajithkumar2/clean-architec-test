import 'package:cchelper/core/failures.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/entities/day_menu.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/entities/meal.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/entities/suggested_meal.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/repositories/meal_planner_repository.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/delete_meal_usecase.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/get_week_menu_usecase.dart';
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/update_meal_usecase.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/bloc/week_menu_bloc.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/bloc/week_menu_event.dart';
import 'package:cchelper/features/weekly_meal_planner/presentation/widgets/week_date_selector.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeMealPlannerRepository implements MealPlannerRepository {
  @override
  Future<Either<Failure, Map<DateTime, DayMenu>>> getWeekMenu(DateTime weekStart) async {
    return Right({
      for (int i = 0; i < 7; i++)
        weekStart.add(Duration(days: i)): DayMenu(
          date: weekStart.add(Duration(days: i)),
          meals: const [],
        ),
    });
  }

  @override
  Future<Either<Failure, Meal>> updateMeal(Meal meal) async => Right(meal);

  @override
  Future<Either<Failure, void>> deleteMeal(String mealId) async => const Right(null);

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
  late WeekMenuBloc bloc;

  setUp(() {
    final repo = _FakeMealPlannerRepository();
    bloc = WeekMenuBloc(
      getWeekMenuUseCase: GetWeekMenuUseCase(repo),
      updateMealUseCase: UpdateMealUseCase(repo),
      deleteMealUseCase: DeleteMealUseCase(repo),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  BoxDecoration? decorationForDay(WidgetTester tester, String dayLabel) {
    final container = tester.widget<AnimatedContainer>(
      find.ancestor(
        of: find.text(dayLabel),
        matching: find.byType(AnimatedContainer),
      ),
    );
    return container.decoration as BoxDecoration?;
  }

  testWidgets('displays all 7 days and highlights Saturday and Sunday in a special color',
      (tester) async {
    // Select Monday 2026-09-14 so Tue-Fri are unselected weekdays and Sat-Sun are unselected weekends
    final monday = DateTime(2026, 9, 14);
    bloc.add(WeekChangedEvent(monday));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
        home: BlocProvider.value(
          value: bloc,
          child: const Scaffold(
            body: WeekDateSelector(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final day in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
      expect(find.text(day), findsOneWidget);
    }

    final tueDecoration = decorationForDay(tester, 'Tue');
    final satDecoration = decorationForDay(tester, 'Sat');
    final sunDecoration = decorationForDay(tester, 'Sun');

    expect(satDecoration?.color, isNotNull);
    expect(sunDecoration?.color, isNotNull);
    expect(satDecoration?.color, equals(sunDecoration?.color));
    expect(satDecoration?.color, isNot(equals(tueDecoration?.color)));

    // Tap Saturday and verify it uses the selected weekend highlight color (distinct from selected weekday)
    final monSelectedDecoration = decorationForDay(tester, 'Mon');
    await tester.tap(find.text('Sat'));
    await tester.pump();
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(bloc.state.selectedDate, DateTime(2026, 9, 19));
    final satSelectedDecoration = decorationForDay(tester, 'Sat');
    expect(satSelectedDecoration?.color, equals(Colors.orange.shade700));
    expect(satSelectedDecoration?.color, isNot(equals(monSelectedDecoration?.color)));
  });
}
