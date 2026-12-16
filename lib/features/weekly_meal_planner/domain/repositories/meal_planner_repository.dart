import 'package:cchelper/core/failures.dart';
import 'package:dartz/dartz.dart';
import '../entities/day_menu.dart';
import '../entities/meal.dart';
import '../entities/suggested_meal.dart';

abstract class MealPlannerRepository {
  Future<Either<Failure, Map<DateTime, DayMenu>>> getWeekMenu(DateTime weekStart);
  Stream<Either<Failure, Map<DateTime, DayMenu>>> watchWeekMenu(DateTime weekStart);
  Future<Either<Failure, Meal>> updateMeal(Meal meal);
  Future<Either<Failure, void>> deleteMeal(String mealId);
  Future<Either<Failure, List<Meal>>> getAllUserMeals();
  Future<Either<Failure, List<SuggestedMeal>>> getSuggestedMeals();
  Future<Either<Failure, Meal>> addSuggestedMealToPlan(
    SuggestedMeal suggestedMeal,
    DateTime date,
  );
}
