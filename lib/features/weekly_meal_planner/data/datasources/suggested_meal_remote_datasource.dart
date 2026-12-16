import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import '../models/suggested_meal_model.dart';

abstract class SuggestedMealRemoteDataSource {
  Future<List<SuggestedMealModel>> getSuggestedMeals();
}

@LazySingleton(as: SuggestedMealRemoteDataSource)
class SuggestedMealRemoteDataSourceImpl implements SuggestedMealRemoteDataSource {
  final FirebaseFirestore _firestore;

  SuggestedMealRemoteDataSourceImpl(this._firestore);

  @override
  Future<List<SuggestedMealModel>> getSuggestedMeals() async {
    final snapshot = await _firestore
        .collection('suggested_meals')
        .where('isActive', isEqualTo: true)
        .get();

    final meals = snapshot.docs.map(SuggestedMealModel.fromFirestore).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return meals;
  }
}
