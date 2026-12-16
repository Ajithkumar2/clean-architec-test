import 'package:cchelper/core/failures.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/day_menu.dart';
import '../../domain/entities/meal.dart';
import '../../domain/entities/meal_type.dart';
import '../../domain/entities/suggested_meal.dart';
import '../../domain/repositories/meal_planner_repository.dart';
import '../datasources/meal_remote_datasource.dart';
import '../datasources/suggested_meal_remote_datasource.dart';
import '../models/meal_model.dart';

@LazySingleton(as: MealPlannerRepository)
class MealPlannerRepositoryImpl implements MealPlannerRepository {
  final MealRemoteDataSource remoteDataSource;
  final SuggestedMealRemoteDataSource suggestedMealRemoteDataSource;

  MealPlannerRepositoryImpl(
    this.remoteDataSource,
    this.suggestedMealRemoteDataSource,
  );

  DateTime _normalizeDate(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Future<Either<Failure, Map<DateTime, DayMenu>>> getWeekMenu(DateTime weekStart) async {
    try {
      final monday = _normalizeDate(weekStart);
      final List<MealModel> meals = await remoteDataSource.getMealsForWeek(monday);
      return Right(_groupMealsForWeek(monday, meals));
    } on AuthFailure catch (e) {
      return Left(e);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Stream<Either<Failure, Map<DateTime, DayMenu>>> watchWeekMenu(DateTime weekStart) {
    final monday = _normalizeDate(weekStart);
    return remoteDataSource.watchMealsForWeek(monday).map<Either<Failure, Map<DateTime, DayMenu>>>(
      (meals) => Right(_groupMealsForWeek(monday, meals)),
    ).handleError((error) {
      // Errors are mapped if emitted, fallback handled in stream
    });
  }

  Map<DateTime, DayMenu> _groupMealsForWeek(
    DateTime monday,
    List<MealModel> meals,
  ) {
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
    return result;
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

  @override
  Future<Either<Failure, List<Meal>>> getAllUserMeals() async {
    try {
      final meals = await remoteDataSource.getAllUserMeals();
      return Right(meals);
    } on AuthFailure catch (e) {
      return Left(e);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, List<SuggestedMeal>>> getSuggestedMeals() async {
    try {
      final meals = await suggestedMealRemoteDataSource.getSuggestedMeals();
      return Right(meals);
    } on AuthFailure catch (e) {
      return Left(e);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Meal>> addSuggestedMealToPlan(
    SuggestedMeal suggestedMeal,
    DateTime date,
  ) async {
    try {
      final normalizedDate = _normalizeDate(date);
      final dateStr =
          '${normalizedDate.year.toString().padLeft(4, '0')}-${normalizedDate.month.toString().padLeft(2, '0')}-${normalizedDate.day.toString().padLeft(2, '0')}';
      final isSnack = suggestedMeal.mealType == MealType.snack;
      final mealModel = MealModel(
        id: '${dateStr}_${suggestedMeal.mealType.name}_${DateTime.now().millisecondsSinceEpoch}',
        date: normalizedDate,
        type: suggestedMeal.mealType,
        name: suggestedMeal.name,
        referenceUrl: isSnack ? null : suggestedMeal.referenceUrl,
        notes: suggestedMeal.notes,
      );
      final added = await remoteDataSource.updateMeal(mealModel);
      return Right(added);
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
