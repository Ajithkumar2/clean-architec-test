import 'package:cchelper/core/failures.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/day_menu.dart';
import '../../domain/entities/meal.dart';
import '../../domain/repositories/meal_planner_repository.dart';
import '../datasources/meal_remote_datasource.dart';
import '../models/meal_model.dart';

@LazySingleton(as: MealPlannerRepository)
class MealPlannerRepositoryImpl implements MealPlannerRepository {
  final MealRemoteDataSource remoteDataSource;

  MealPlannerRepositoryImpl(this.remoteDataSource);

  DateTime _normalizeDate(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Future<Either<Failure, Map<DateTime, DayMenu>>> getWeekMenu(DateTime weekStart) async {
    try {
      final monday = _normalizeDate(weekStart);
      final List<MealModel> meals = await remoteDataSource.getMealsForWeek(monday);

      // Group meals by normalized date for Mon - Sun
      final Map<DateTime, List<Meal>> grouped = {};
      for (int i = 0; i < 7; i++) {
        final date = monday.add(Duration(days: i));
        grouped[date] = [];
      }

      for (final meal in meals) {
        final mealDate = _normalizeDate(meal.date);
        if (grouped.containsKey(mealDate)) {
          grouped[mealDate]!.add(meal);
        } else {
          grouped[mealDate] = [meal];
        }
      }

      final Map<DateTime, DayMenu> result = {};
      for (final entry in grouped.entries) {
        result[entry.key] = DayMenu(
          date: entry.key,
          meals: entry.value,
        );
      }

      return Right(result);
    } on AuthFailure catch (e) {
      return Left(e);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Meal>> updateMeal(Meal meal) async {
    try {
      final mealModel = MealModel.fromEntity(meal);
      final updated = await remoteDataSource.updateMeal(mealModel);
      return Right(updated);
    } on AuthFailure catch (e) {
      return Left(e);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteMeal(String mealId) async {
    try {
      await remoteDataSource.deleteMeal(mealId);
      return const Right(null);
    } on AuthFailure catch (e) {
      return Left(e);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  Failure _mapFirebaseException(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
      case 'network-request-failed':
        return NetworkFailure();
      case 'permission-denied':
      case 'unauthenticated':
        return AuthFailure(e.message ?? 'You do not have permission to access these meals.');
      default:
        return ServerFailure();
    }
  }
}
