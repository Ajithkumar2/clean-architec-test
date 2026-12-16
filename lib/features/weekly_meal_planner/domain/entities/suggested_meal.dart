import 'package:equatable/equatable.dart';
import 'meal_type.dart';

class SuggestedMeal extends Equatable {
  final String id;
  final String name;
  final MealType mealType;
  final String? referenceUrl;
  final String notes;
  final bool isActive;
  final int sortOrder;

  const SuggestedMeal({
    required this.id,
    required this.name,
    required this.mealType,
    this.referenceUrl,
    required this.notes,
    required this.isActive,
    required this.sortOrder,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        mealType,
        referenceUrl,
        notes,
        isActive,
        sortOrder,
      ];
}
