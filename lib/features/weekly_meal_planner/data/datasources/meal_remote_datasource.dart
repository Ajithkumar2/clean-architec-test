import 'package:cchelper/core/failures.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../models/meal_model.dart';

abstract class MealRemoteDataSource {
  Future<List<MealModel>> getMealsForWeek(DateTime weekStart);
  Stream<List<MealModel>> watchMealsForWeek(DateTime weekStart);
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

  Future<CollectionReference<Map<String, dynamic>>> _activeMealsCollection(
    String uid,
  ) async {
    final userDoc = await _firestore.collection('users').doc(uid).get();
    final activePlanId = userDoc.data()?['activePlanId'] as String?;
    return _mealsCollectionForPlan(uid, activePlanId);
  }

  CollectionReference<Map<String, dynamic>> _mealsCollectionForPlan(
    String uid,
    String? activePlanId,
  ) {
    if (activePlanId != null && activePlanId.isNotEmpty) {
      return _firestore
          .collection('meal_plans')
          .doc(activePlanId)
          .collection('meals');
    }
    return _firestore.collection('users').doc(uid).collection('meals');
  }

  String _formatDate(DateTime d) {
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  DateTime _normalizeDate(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Future<List<MealModel>> getMealsForWeek(DateTime weekStart) async {
    final uid = await _requireUid();
    final collection = await _activeMealsCollection(uid);
    final monday = _normalizeDate(weekStart);
    final sunday = monday.add(const Duration(days: 6));

    final snapshot = await collection
        .where('date', isGreaterThanOrEqualTo: _formatDate(monday))
        .where('date', isLessThanOrEqualTo: _formatDate(sunday))
        .orderBy('date')
        .get();

    return snapshot.docs.map(MealModel.fromFirestore).toList();
  }

  @override
  Stream<List<MealModel>> watchMealsForWeek(DateTime weekStart) {
    final monday = _normalizeDate(weekStart);
    final sunday = monday.add(const Duration(days: 6));
    final startStr = _formatDate(monday);
    final endStr = _formatDate(sunday);

    return _authRepository.authStateChanges.asyncExpand((user) {
      if (user == null || user.uid.isEmpty) {
        return Stream.value(const <MealModel>[]);
      }
      return _firestore
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .asyncExpand((userDoc) {
        final activePlanId = userDoc.data()?['activePlanId'] as String?;
        final collection = _mealsCollectionForPlan(user.uid, activePlanId);
        return collection
            .where('date', isGreaterThanOrEqualTo: startStr)
            .where('date', isLessThanOrEqualTo: endStr)
            .orderBy('date')
            .snapshots()
            .map((snapshot) => snapshot.docs.map(MealModel.fromFirestore).toList());
      });
    });
  }

  @override
  Future<List<MealModel>> getAllUserMeals() async {
    final uid = await _requireUid();
    final collection = await _activeMealsCollection(uid);
    final snapshot = await collection
        .orderBy('date', descending: true)
        .limit(100)
        .get();

    return snapshot.docs.map(MealModel.fromFirestore).toList();
  }

  @override
  Future<MealModel> updateMeal(MealModel meal) async {
    final uid = await _requireUid();
    final collection = await _activeMealsCollection(uid);
    final docRef = collection.doc(meal.id);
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
    final collection = await _activeMealsCollection(uid);
    await collection.doc(mealId).delete();
  }
}
