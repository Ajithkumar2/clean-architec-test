import 'package:equatable/equatable.dart';
import '../../domain/entities/meal.dart';
import '../../domain/entities/meal_type.dart';
import '../../domain/entities/suggested_meal.dart';

abstract class MealLibraryEvent extends Equatable {
  const MealLibraryEvent();

  @override
  List<Object?> get props => [];
}

class LoadYourMeals extends MealLibraryEvent {
  const LoadYourMeals();
}

class LoadSuggestedMeals extends MealLibraryEvent {
  const LoadSuggestedMeals();
}

class SuggestedFilterChanged extends MealLibraryEvent {
  final MealType? mealType;

  const SuggestedFilterChanged(this.mealType);

  @override
  List<Object?> get props => [mealType];
}

class YourMealsFilterChanged extends MealLibraryEvent {
  final MealType? mealType;

  const YourMealsFilterChanged(this.mealType);

  @override
  List<Object?> get props => [mealType];
}

class AddSuggestedToPlanRequested extends MealLibraryEvent {
  final SuggestedMeal suggestedMeal;
  final DateTime date;

  const AddSuggestedToPlanRequested({
    required this.suggestedMeal,
    required this.date,
  });

  @override
  List<Object?> get props => [suggestedMeal, date];
}

class DeleteUserMealRequested extends MealLibraryEvent {
  final Meal meal;

  const DeleteUserMealRequested(this.meal);

  @override
  List<Object?> get props => [meal];
}
