import 'package:equatable/equatable.dart';
import '../../domain/entities/meal.dart';
import '../../domain/entities/meal_type.dart';
import '../../domain/entities/suggested_meal.dart';

enum MealLibraryTabStatus { initial, loading, loaded, error }

class MealLibraryState extends Equatable {
  final MealLibraryTabStatus yourMealsStatus;
  final List<Meal> yourMeals;
  final String? yourMealsError;
  final MealType? yourMealsFilter;

  final MealLibraryTabStatus suggestedMealsStatus;
  final List<SuggestedMeal> suggestedMeals;
  final String? suggestedMealsError;
  final MealType? filter;

  final bool isAddingToPlan;
  final String? addSuccessMessage;
  final String? addErrorMessage;
  final int addActionCounter;

  final Meal? lastDeletedMeal;
  final int deleteActionCounter;

  const MealLibraryState({
    required this.yourMealsStatus,
    required this.yourMeals,
    this.yourMealsError,
    this.yourMealsFilter,
    required this.suggestedMealsStatus,
    required this.suggestedMeals,
    this.suggestedMealsError,
    this.filter,
    required this.isAddingToPlan,
    this.addSuccessMessage,
    this.addErrorMessage,
    required this.addActionCounter,
    this.lastDeletedMeal,
    required this.deleteActionCounter,
  });

  factory MealLibraryState.initial() {
    return const MealLibraryState(
      yourMealsStatus: MealLibraryTabStatus.initial,
      yourMeals: [],
      yourMealsError: null,
      yourMealsFilter: null,
      suggestedMealsStatus: MealLibraryTabStatus.initial,
      suggestedMeals: [],
      suggestedMealsError: null,
      filter: null,
      isAddingToPlan: false,
      addSuccessMessage: null,
      addErrorMessage: null,
      addActionCounter: 0,
      lastDeletedMeal: null,
      deleteActionCounter: 0,
    );
  }

  List<Meal> get filteredYourMeals {
    if (yourMealsFilter == null) return yourMeals;
    return yourMeals.where((m) => m.type == yourMealsFilter).toList();
  }

  List<SuggestedMeal> get filteredSuggestedMeals {
    if (filter == null) return suggestedMeals;
    return suggestedMeals.where((m) => m.mealType == filter).toList();
  }

  MealLibraryState copyWith({
    MealLibraryTabStatus? yourMealsStatus,
    List<Meal>? yourMeals,
    String? yourMealsError,
    bool clearYourMealsError = false,
    MealType? yourMealsFilter,
    bool clearYourMealsFilter = false,
    MealLibraryTabStatus? suggestedMealsStatus,
    List<SuggestedMeal>? suggestedMeals,
    String? suggestedMealsError,
    bool clearSuggestedMealsError = false,
    MealType? filter,
    bool clearFilter = false,
    bool? isAddingToPlan,
    String? addSuccessMessage,
    bool clearAddSuccessMessage = false,
    String? addErrorMessage,
    bool clearAddErrorMessage = false,
    int? addActionCounter,
    Meal? lastDeletedMeal,
    bool clearLastDeletedMeal = false,
    int? deleteActionCounter,
  }) {
    return MealLibraryState(
      yourMealsStatus: yourMealsStatus ?? this.yourMealsStatus,
      yourMeals: yourMeals ?? this.yourMeals,
      yourMealsError:
          clearYourMealsError ? null : (yourMealsError ?? this.yourMealsError),
      yourMealsFilter: clearYourMealsFilter
          ? null
          : (yourMealsFilter ?? this.yourMealsFilter),
      suggestedMealsStatus: suggestedMealsStatus ?? this.suggestedMealsStatus,
      suggestedMeals: suggestedMeals ?? this.suggestedMeals,
      suggestedMealsError: clearSuggestedMealsError
          ? null
          : (suggestedMealsError ?? this.suggestedMealsError),
      filter: clearFilter ? null : (filter ?? this.filter),
      isAddingToPlan: isAddingToPlan ?? this.isAddingToPlan,
      addSuccessMessage: clearAddSuccessMessage
          ? null
          : (addSuccessMessage ?? this.addSuccessMessage),
      addErrorMessage: clearAddErrorMessage
          ? null
          : (addErrorMessage ?? this.addErrorMessage),
      addActionCounter: addActionCounter ?? this.addActionCounter,
      lastDeletedMeal: clearLastDeletedMeal
          ? null
          : (lastDeletedMeal ?? this.lastDeletedMeal),
      deleteActionCounter: deleteActionCounter ?? this.deleteActionCounter,
    );
  }

  @override
  List<Object?> get props => [
        yourMealsStatus,
        yourMeals,
        yourMealsError,
        yourMealsFilter,
        suggestedMealsStatus,
        suggestedMeals,
        suggestedMealsError,
        filter,
        isAddingToPlan,
        addSuccessMessage,
        addErrorMessage,
        addActionCounter,
        lastDeletedMeal,
        deleteActionCounter,
      ];
}
