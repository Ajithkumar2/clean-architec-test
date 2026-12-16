import 'package:cchelper/core/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../entities/meal.dart';
import '../entities/suggested_meal.dart';
import '../repositories/meal_planner_repository.dart';

@lazySingleton
class AddSuggestedMealToPlan {
  final MealPlannerRepository repository;

  AddSuggestedMealToPlan(this.repository);

  Future<Either<Failure, Meal>> call(
    SuggestedMeal suggestedMeal,
    DateTime date,
  ) async {
    return await repository.addSuggestedMealToPlan(suggestedMeal, date);
  }
}
