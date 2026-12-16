import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/meal_type.dart';
import '../../domain/entities/suggested_meal.dart';

class SuggestedMealModel extends SuggestedMeal {
  const SuggestedMealModel({
    required super.id,
    required super.name,
    required super.mealType,
    super.referenceUrl,
    required super.notes,
    required super.isActive,
    required super.sortOrder,
  });

  factory SuggestedMealModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final mealType = MealType.fromString(data['mealType'] as String? ?? 'breakfast');
    return SuggestedMealModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      mealType: mealType,
      referenceUrl: mealType == MealType.snack
          ? null
          : data['referenceUrl'] as String?,
      notes: data['notes'] as String? ?? '',
      isActive: data['isActive'] as bool? ?? true,
      sortOrder: (data['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }
}
