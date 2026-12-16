import 'package:cchelper/core/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../entities/suggested_meal.dart';
import '../repositories/meal_planner_repository.dart';

@lazySingleton
class GetSuggestedMeals {
  final MealPlannerRepository repository;

  GetSuggestedMeals(this.repository);

  Future<Either<Failure, List<SuggestedMeal>>> call() async {
    return await repository.getSuggestedMeals();
  }
}
