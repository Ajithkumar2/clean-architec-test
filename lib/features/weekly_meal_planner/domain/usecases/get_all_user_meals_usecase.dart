import 'package:cchelper/core/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../entities/meal.dart';
import '../repositories/meal_planner_repository.dart';

@lazySingleton
class GetAllUserMeals {
  final MealPlannerRepository repository;

  GetAllUserMeals(this.repository);

  Future<Either<Failure, List<Meal>>> call() async {
    return await repository.getAllUserMeals();
  }
}
