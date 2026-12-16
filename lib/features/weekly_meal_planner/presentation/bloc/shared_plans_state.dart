import 'package:equatable/equatable.dart';
import '../../domain/entities/meal_plan.dart';
import '../../domain/entities/plan_invite.dart';

class SharedPlansState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final String? activePlanId;
  final List<MealPlan> sharedPlans;
  final List<PlanInvite> pendingInvites;
  final String? successMessage;
  final String? errorMessage;
  final int actionCounter;
  final bool shouldReloadPlanner;

  const SharedPlansState({
    required this.isLoading,
    required this.isSubmitting,
    this.activePlanId,
    required this.sharedPlans,
    required this.pendingInvites,
    this.successMessage,
    this.errorMessage,
    required this.actionCounter,
    required this.shouldReloadPlanner,
  });

  factory SharedPlansState.initial() {
    return const SharedPlansState(
      isLoading: false,
      isSubmitting: false,
      activePlanId: null,
      sharedPlans: [],
      pendingInvites: [],
      successMessage: null,
      errorMessage: null,
      actionCounter: 0,
      shouldReloadPlanner: false,
    );
  }

  SharedPlansState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? activePlanId,
    bool clearActivePlanId = false,
    List<MealPlan>? sharedPlans,
    List<PlanInvite>? pendingInvites,
    String? successMessage,
    bool clearSuccessMessage = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    int? actionCounter,
    bool? shouldReloadPlanner,
  }) {
    return SharedPlansState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      activePlanId:
          clearActivePlanId ? null : (activePlanId ?? this.activePlanId),
      sharedPlans: sharedPlans ?? this.sharedPlans,
      pendingInvites: pendingInvites ?? this.pendingInvites,
      successMessage: clearSuccessMessage
          ? null
          : (successMessage ?? this.successMessage),
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      actionCounter: actionCounter ?? this.actionCounter,
      shouldReloadPlanner: shouldReloadPlanner ?? false,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        activePlanId,
        sharedPlans,
        pendingInvites,
        successMessage,
        errorMessage,
        actionCounter,
        shouldReloadPlanner,
      ];
}
