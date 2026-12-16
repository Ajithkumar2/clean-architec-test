import 'package:cchelper/core/failures.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../models/meal_model.dart';

abstract class MealRemoteDataSource {
  Future<List<MealModel>> getMealsForWeek(DateTime weekStart);
  Future<List<MealModel>> getAllUserMeals();
  Future<MealModel> updateMeal(MealModel meal);
  Future<void> deleteMeal(String mealId);
}

@LazySingleton(as: MealRemoteDataSource)
class MealRemoteDataSourceImpl implements MealRemoteDataSource {
  final FirebaseFirestore _firestore;
  final AuthRepository _authRepository;

  MealRemoteDataSourceImpl(this._firestore, this._authRepository);

  Future<String> _requireUid() async {
    final result = await _authRepository.getCurrentUser();
    return result.fold(
      (failure) => throw AuthFailure('Unable to verify signed-in user.'),
      (user) {
        if (user == null || user.uid.isEmpty) {
          throw AuthFailure('You must be signed in to access your meal plan.');
        }
        return user.uid;
      },
    );
  }

  CollectionReference<Map<String, dynamic>> _mealsCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('meals');
  }

  String _formatDate(DateTime d) {
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  DateTime _normalizeDate(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Future<List<MealModel>> getMealsForWeek(DateTime weekStart) async {
    final uid = await _requireUid();
    final monday = _normalizeDate(weekStart);
    final sunday = monday.add(const Duration(days: 6));

    final snapshot = await _mealsCollection(uid)
        .where('date', isGreaterThanOrEqualTo: _formatDate(monday))
        .where('date', isLessThanOrEqualTo: _formatDate(sunday))
        .orderBy('date')
        .get();

    return snapshot.docs.map(MealModel.fromFirestore).toList();
  }

  @override
  Future<List<MealModel>> getAllUserMeals() async {
    final uid = await _requireUid();
    final snapshot = await _mealsCollection(uid)
        .orderBy('date', descending: true)
        .limit(100)
        .get();

    return snapshot.docs.map(MealModel.fromFirestore).toList();
  }

  @override
  Future<MealModel> updateMeal(MealModel meal) async {
    final uid = await _requireUid();
    final docRef = _mealsCollection(uid).doc(meal.id);
    final existing = await docRef.get();
    final needsCreatedAt =
        !existing.exists || existing.data()?['createdAt'] == null;

    await docRef.set(
      meal.toFirestore(isCreate: needsCreatedAt),
      SetOptions(merge: true),
    );
    return meal;
  }

  @override
  Future<void> deleteMeal(String mealId) async {
    final uid = await _requireUid();
    await _mealsCollection(uid).doc(mealId).delete();
  }
}
