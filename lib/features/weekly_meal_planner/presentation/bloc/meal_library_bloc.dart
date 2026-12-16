import 'package:cchelper/core/failures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/meal.dart';
import '../../domain/entities/suggested_meal.dart';
import '../../domain/usecases/add_suggested_meal_to_plan_usecase.dart';
import '../../domain/usecases/delete_meal_usecase.dart';
import '../../domain/usecases/get_all_user_meals_usecase.dart';
import '../../domain/usecases/get_suggested_meals_usecase.dart';
import 'meal_library_event.dart';
import 'meal_library_state.dart';

@injectable
class MealLibraryBloc extends Bloc<MealLibraryEvent, MealLibraryState> {
  final GetAllUserMeals getAllUserMeals;
  final GetSuggestedMeals getSuggestedMeals;
  final AddSuggestedMealToPlan addSuggestedMealToPlan;
  final DeleteMealUseCase deleteMealUseCase;

  MealLibraryBloc({
    required this.getAllUserMeals,
    required this.getSuggestedMeals,
    required this.addSuggestedMealToPlan,
    required this.deleteMealUseCase,
  }) : super(MealLibraryState.initial()) {
    on<LoadYourMeals>(_onLoadYourMeals);
    on<LoadSuggestedMeals>(_onLoadSuggestedMeals);
    on<YourMealsFilterChanged>(_onYourMealsFilterChanged);
    on<SuggestedFilterChanged>(_onSuggestedFilterChanged);
    on<AddSuggestedToPlanRequested>(_onAddSuggestedToPlanRequested);
    on<DeleteUserMealRequested>(_onDeleteUserMealRequested);
  }

  Future<void> _onLoadYourMeals(
    LoadYourMeals event,
    Emitter<MealLibraryState> emit,
  ) async {
    emit(state.copyWith(
      yourMealsStatus: MealLibraryTabStatus.loading,
      clearYourMealsError: true,
    ));

    final result = await getAllUserMeals();
    result.fold(
      (failure) => emit(state.copyWith(
        yourMealsStatus: MealLibraryTabStatus.error,
        yourMealsError: _mapFailureToMessage(failure),
      )),
      (meals) => emit(state.copyWith(
        yourMealsStatus: MealLibraryTabStatus.loaded,
        yourMeals: List<Meal>.from(meals),
        clearYourMealsError: true,
      )),
    );
  }

  Future<void> _onLoadSuggestedMeals(
    LoadSuggestedMeals event,
    Emitter<MealLibraryState> emit,
  ) async {
    emit(state.copyWith(
      suggestedMealsStatus: MealLibraryTabStatus.loading,
      clearSuggestedMealsError: true,
    ));

    final result = await getSuggestedMeals();
    result.fold(
      (failure) => emit(state.copyWith(
        suggestedMealsStatus: MealLibraryTabStatus.error,
        suggestedMealsError: _mapFailureToMessage(failure),
      )),
      (meals) => emit(state.copyWith(
        suggestedMealsStatus: MealLibraryTabStatus.loaded,
        suggestedMeals: List<SuggestedMeal>.from(meals),
        clearSuggestedMealsError: true,
      )),
    );
  }

  void _onYourMealsFilterChanged(
    YourMealsFilterChanged event,
    Emitter<MealLibraryState> emit,
  ) {
    emit(state.copyWith(
      yourMealsFilter: event.mealType,
      clearYourMealsFilter: event.mealType == null,
    ));
  }

  void _onSuggestedFilterChanged(
    SuggestedFilterChanged event,
    Emitter<MealLibraryState> emit,
  ) {
    emit(state.copyWith(
      filter: event.mealType,
      clearFilter: event.mealType == null,
    ));
  }

  Future<void> _onAddSuggestedToPlanRequested(
    AddSuggestedToPlanRequested event,
    Emitter<MealLibraryState> emit,
  ) async {
    emit(state.copyWith(
      isAddingToPlan: true,
      clearAddSuccessMessage: true,
      clearAddErrorMessage: true,
    ));

    final result = await addSuggestedMealToPlan(event.suggestedMeal, event.date);
    result.fold(
      (failure) => emit(state.copyWith(
        isAddingToPlan: false,
        addErrorMessage: _mapFailureToMessage(failure),
        addActionCounter: state.addActionCounter + 1,
      )),
      (addedMeal) {
        final dateStr =
            '${addedMeal.date.year.toString().padLeft(4, '0')}-${addedMeal.date.month.toString().padLeft(2, '0')}-${addedMeal.date.day.toString().padLeft(2, '0')}';
        emit(state.copyWith(
          isAddingToPlan: false,
          addSuccessMessage: 'Added "${addedMeal.name}" to $dateStr',
          addActionCounter: state.addActionCounter + 1,
        ));
        add(const LoadYourMeals());
      },
    );
  }

  Future<void> _onDeleteUserMealRequested(
    DeleteUserMealRequested event,
    Emitter<MealLibraryState> emit,
  ) async {
    final previousMeals = state.yourMeals;
    final updatedMeals =
        previousMeals.where((m) => m.id != event.meal.id).toList();

    emit(state.copyWith(
      yourMeals: updatedMeals,
      clearAddSuccessMessage: true,
      clearAddErrorMessage: true,
    ));

    final result = await deleteMealUseCase(event.meal.id);
    result.fold(
      (failure) => emit(state.copyWith(
        yourMeals: previousMeals,
        addErrorMessage: _mapFailureToMessage(failure),
        addActionCounter: state.addActionCounter + 1,
      )),
      (_) => emit(state.copyWith(
        lastDeletedMeal: event.meal,
        deleteActionCounter: state.deleteActionCounter + 1,
      )),
    );
  }

  String _mapFailureToMessage(Failure failure) {
    if (failure is NetworkFailure) {
      return 'No internet connection. Please check your network and try again.';
    }
    if (failure is AuthFailure) {
      return failure.message;
    }
    if (failure is ServerFailure) {
      return 'Failed to reach Firestore. Please try again.';
    }
    return 'An unexpected error occurred. Please try again.';
  }
}
