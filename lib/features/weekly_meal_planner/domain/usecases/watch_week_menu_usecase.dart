import 'package:cchelper/core/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../entities/day_menu.dart';
import '../repositories/meal_planner_repository.dart';

@lazySingleton
class WatchWeekMenuUseCase {
  final MealPlannerRepository repository;

  WatchWeekMenuUseCase(this.repository);

  Stream<Either<Failure, Map<DateTime, DayMenu>>> call(DateTime weekStart) {
    return repository.watchWeekMenu(weekStart);
  }
}
