import 'dart:async';

import 'package:cchelper/core/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/day_menu.dart';
import '../../domain/entities/meal.dart';
import '../../domain/usecases/delete_meal_usecase.dart';
import '../../domain/usecases/get_week_menu_usecase.dart';
import '../../domain/usecases/update_meal_usecase.dart';
import '../../domain/usecases/watch_week_menu_usecase.dart';
import 'week_menu_event.dart';
import 'week_menu_state.dart';

@injectable
class WeekMenuBloc extends Bloc<WeekMenuEvent, WeekMenuState> {
  final GetWeekMenuUseCase getWeekMenuUseCase;
  final UpdateMealUseCase updateMealUseCase;
  final DeleteMealUseCase deleteMealUseCase;
  final WatchWeekMenuUseCase? watchWeekMenuUseCase;

  StreamSubscription<Either<Failure, Map<DateTime, DayMenu>>>?
      _weekMenuSubscription;

  WeekMenuBloc({
    required this.getWeekMenuUseCase,
    required this.updateMealUseCase,
    required this.deleteMealUseCase,
    this.watchWeekMenuUseCase,
  }) : super(WeekMenuState.initial()) {
    on<LoadWeekMenuEvent>(_onLoadWeekMenu);
    on<ShiftWeekEvent>(_onShiftWeek);
    on<SelectDateEvent>(_onSelectDate);
    on<WeekChangedEvent>(_onWeekChanged);
    on<AddMealEvent>(_onAddMeal);
    on<UpdateMealEvent>(_onUpdateMeal);
    on<DeleteMealEvent>(_onDeleteMeal);
    on<ToggleMealEditMode>(_onToggleMealEditMode);
    on<CancelMealEditEvent>(_onCancelMealEdit);
    on<ClearWeekMenuEvent>(_onClearWeekMenu);
    on<WeekMenuStreamUpdatedEvent>(_onWeekMenuStreamUpdated);
  }

  DateTime _normalizeDate(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _onLoadWeekMenu(
    LoadWeekMenuEvent event,
    Emitter<WeekMenuState> emit,
  ) async {
    final weekStart = _normalizeDate(event.weekStart ?? state.currentWeekStart);

    emit(state.copyWith(status: WeekMenuStatus.loading, errorMessage: null));

    final result = await getWeekMenuUseCase(weekStart);

    result.fold(
      (failure) {
        emit(state.copyWith(
          status: WeekMenuStatus.error,
          errorMessage: 'Failed to load meal plan. Please try again.',
        ));
      },
      (weekMenus) {
        final updatedMenus = Map<DateTime, DayMenu>.from(state.weeklyMenus)
          ..addAll(weekMenus);

        emit(state.copyWith(
          status: WeekMenuStatus.loaded,
          weeklyMenus: updatedMenus,
          errorMessage: null,
        ));
      },
    );

    _subscribeToWeek(weekStart);
  }

  void _subscribeToWeek(DateTime weekStart) {
    final watchUseCase = watchWeekMenuUseCase;
    if (watchUseCase == null) return;

    _weekMenuSubscription?.cancel();
    _weekMenuSubscription = watchUseCase(weekStart).listen((either) {
      either.fold(
        (_) {},
        (weekMenus) => add(WeekMenuStreamUpdatedEvent(weekMenus)),
      );
    });
  }

  Future<void> _onShiftWeek(
    ShiftWeekEvent event,
    Emitter<WeekMenuState> emit,
  ) async {
    final newWeekStart = _normalizeDate(
      state.currentWeekStart.add(Duration(days: event.deltaWeeks * 7)),
    );
    final newWeekDates = List.generate(
      7,
      (index) => newWeekStart.add(Duration(days: index)),
    );

    // Keep the same day of week index (0 = Mon, 6 = Sun)
    int currentDayIndex = state.selectedDate.difference(state.currentWeekStart).inDays;
    if (currentDayIndex < 0 || currentDayIndex > 6) {
      currentDayIndex = 0;
    }
    final newSelectedDate = newWeekStart.add(Duration(days: currentDayIndex));

    emit(state.copyWith(
      currentWeekStart: newWeekStart,
      weekDates: newWeekDates,
      selectedDate: newSelectedDate,
    ));

    // Check if the new week's dates are already fully cached
    final allDatesCached = newWeekDates.every(
      (date) => state.weeklyMenus.containsKey(_normalizeDate(date)),
    );

    if (!allDatesCached) {
      add(LoadWeekMenuEvent(weekStart: newWeekStart));
    }
  }

  void _onSelectDate(
    SelectDateEvent event,
    Emitter<WeekMenuState> emit,
  ) {
    final normalizedDate = _normalizeDate(event.selectedDate);
    if (normalizedDate != state.selectedDate) {
      emit(state.copyWith(selectedDate: normalizedDate));

      // If the selected date isn't cached yet, fetch the week
      if (!state.weeklyMenus.containsKey(normalizedDate)) {
        add(LoadWeekMenuEvent(weekStart: state.currentWeekStart));
      }
    }
  }

  void _onWeekChanged(
    WeekChangedEvent event,
    Emitter<WeekMenuState> emit,
  ) {
    final normalizedDate = _normalizeDate(event.selectedDate);
    // Find Monday of the week containing the selected date
    final monday = normalizedDate.subtract(
      Duration(days: normalizedDate.weekday - DateTime.monday),
    );
    final newWeekDates = List.generate(
      7,
      (index) => monday.add(Duration(days: index)),
    );

    emit(state.copyWith(
      currentWeekStart: monday,
      weekDates: newWeekDates,
      selectedDate: normalizedDate,
    ));

    final allDatesCached = newWeekDates.every(
      (date) => state.weeklyMenus.containsKey(_normalizeDate(date)),
    );

    if (!allDatesCached) {
      add(LoadWeekMenuEvent(weekStart: monday));
    }
  }

  Future<void> _onAddMeal(
    AddMealEvent event,
    Emitter<WeekMenuState> emit,
  ) async {
    final previousMenus = state.weeklyMenus;
    final previousEditingMealId = state.editingMealId;

    final mealDate = _normalizeDate(event.meal.date);
    final existingDayMenu =
        state.weeklyMenus[mealDate] ?? DayMenu(date: mealDate, meals: const []);

    final exists = existingDayMenu.meals.any((m) => m.id == event.meal.id);
    final List<Meal> updatedMeals = exists
        ? existingDayMenu.meals
            .map((m) => m.id == event.meal.id ? event.meal : m)
            .toList()
        : (List<Meal>.from(existingDayMenu.meals)..add(event.meal));

    final updatedDayMenu = existingDayMenu.copyWith(meals: updatedMeals);
    final updatedWeeklyMenus = Map<DateTime, DayMenu>.from(state.weeklyMenus);
    updatedWeeklyMenus[mealDate] = updatedDayMenu;

    emit(state.copyWith(
      weeklyMenus: updatedWeeklyMenus,
      errorMessage: null,
      editingMealId: event.meal.id,
    ));

    final result = await updateMealUseCase(event.meal);

    result.fold(
      (failure) {
        emit(state.copyWith(
          weeklyMenus: previousMenus,
          editingMealId: previousEditingMealId,
          clearEditingMealId: previousEditingMealId == null,
          errorMessage: 'Failed to add meal. Please try again.',
        ));
      },
      (_) {},
    );
  }

  Future<void> _onUpdateMeal(
    UpdateMealEvent event,
    Emitter<WeekMenuState> emit,
  ) async {
    final previousMenus = state.weeklyMenus;

    final mealDate = _normalizeDate(event.meal.date);
    final existingDayMenu =
        state.weeklyMenus[mealDate] ?? DayMenu(date: mealDate, meals: const []);

    final exists = existingDayMenu.meals.any((m) => m.id == event.meal.id);
    final List<Meal> updatedMeals = exists
        ? existingDayMenu.meals
            .map((meal) => meal.id == event.meal.id ? event.meal : meal)
            .toList()
        : (List<Meal>.from(existingDayMenu.meals)..add(event.meal));

    final updatedDayMenu = existingDayMenu.copyWith(meals: updatedMeals);
    final updatedWeeklyMenus = Map<DateTime, DayMenu>.from(state.weeklyMenus);
    updatedWeeklyMenus[mealDate] = updatedDayMenu;

    emit(state.copyWith(
      weeklyMenus: updatedWeeklyMenus,
      errorMessage: null,
      clearEditingMealId: state.editingMealId == event.meal.id,
    ));

    final result = await updateMealUseCase(event.meal);

    result.fold(
      (failure) {
        emit(state.copyWith(
          weeklyMenus: previousMenus,
          clearEditingMealId: true,
          errorMessage: _mapFailureToMessage(
            failure,
            fallback: 'Failed to update meal. Please try again.',
          ),
        ));
      },
      (_) {},
    );
  }

  Future<void> _onDeleteMeal(
    DeleteMealEvent event,
    Emitter<WeekMenuState> emit,
  ) async {
    final previousMenus = state.weeklyMenus;
    final previousEditingMealId = state.editingMealId;

    final mealDate = _normalizeDate(event.date);
    final existingDayMenu = state.weeklyMenus[mealDate];

    if (existingDayMenu != null) {
      final updatedMeals =
          existingDayMenu.meals.where((m) => m.id != event.mealId).toList();
      final updatedDayMenu = existingDayMenu.copyWith(meals: updatedMeals);
      final updatedWeeklyMenus = Map<DateTime, DayMenu>.from(state.weeklyMenus);
      updatedWeeklyMenus[mealDate] = updatedDayMenu;

      emit(state.copyWith(
        weeklyMenus: updatedWeeklyMenus,
        errorMessage: null,
        clearEditingMealId: state.editingMealId == event.mealId,
      ));
    }

    final result = await deleteMealUseCase(event.mealId);

    result.fold(
      (failure) {
        emit(state.copyWith(
          weeklyMenus: previousMenus,
          editingMealId: previousEditingMealId,
          clearEditingMealId: previousEditingMealId == null,
          errorMessage: 'Failed to delete meal. Please try again.',
        ));
      },
      (_) {},
    );
  }

  void _onToggleMealEditMode(
    ToggleMealEditMode event,
    Emitter<WeekMenuState> emit,
  ) {
    if (state.editingMealId == event.mealId) {
      emit(state.copyWith(clearEditingMealId: true));
    } else {
      emit(state.copyWith(editingMealId: event.mealId));
    }
  }

  void _onCancelMealEdit(
    CancelMealEditEvent event,
    Emitter<WeekMenuState> emit,
  ) {
    emit(state.copyWith(clearEditingMealId: true));
  }

  void _onClearWeekMenu(
    ClearWeekMenuEvent event,
    Emitter<WeekMenuState> emit,
  ) {
    _weekMenuSubscription?.cancel();
    _weekMenuSubscription = null;
    emit(WeekMenuState.initial());
  }

  void _onWeekMenuStreamUpdated(
    WeekMenuStreamUpdatedEvent event,
    Emitter<WeekMenuState> emit,
  ) {
    final updatedMenus = Map<DateTime, DayMenu>.from(state.weeklyMenus)
      ..addAll(event.weekMenus);
    emit(state.copyWith(
      status: WeekMenuStatus.loaded,
      weeklyMenus: updatedMenus,
      errorMessage: null,
    ));
  }

  @override
  Future<void> close() {
    _weekMenuSubscription?.cancel();
    return super.close();
  }

  String _mapFailureToMessage(Failure failure, {required String fallback}) {
    if (failure is NetworkFailure) {
      return 'No internet connection. Please check your network and try again.';
    }
    if (failure is AuthFailure) {
      return failure.message;
    }
    return fallback;
  }
}
