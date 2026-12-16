import 'dart:async';

import 'package:cchelper/core/failures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/meal_plan.dart';
import '../../domain/entities/plan_invite.dart';
import '../../domain/usecases/shared_plan_usecases.dart';
import 'shared_plans_event.dart';
import 'shared_plans_state.dart';

@injectable
class SharedPlansBloc extends Bloc<SharedPlansEvent, SharedPlansState> {
  final GetActivePlanId getActivePlanId;
  final SetActivePlanId setActivePlanId;
  final WatchMySharedPlans watchMySharedPlans;
  final WatchPendingInvites watchPendingInvites;
  final CreateSharedPlan createSharedPlan;
  final InviteMemberToPlan inviteMemberToPlan;
  final AcceptPlanInvite acceptPlanInvite;
  final DeclinePlanInvite declinePlanInvite;
  final LeaveSharedPlan leaveSharedPlan;

  StreamSubscription<List<MealPlan>>? _plansSub;
  StreamSubscription<List<PlanInvite>>? _invitesSub;

  SharedPlansBloc({
    required this.getActivePlanId,
    required this.setActivePlanId,
    required this.watchMySharedPlans,
    required this.watchPendingInvites,
    required this.createSharedPlan,
    required this.inviteMemberToPlan,
    required this.acceptPlanInvite,
    required this.declinePlanInvite,
    required this.leaveSharedPlan,
  }) : super(SharedPlansState.initial()) {
    on<SharedPlansStarted>(_onStarted);
    on<SharedPlansListUpdated>(_onPlansUpdated);
    on<PendingInvitesUpdated>(_onInvitesUpdated);
    on<CreateSharedPlanRequested>(_onCreateSharedPlan);
    on<SwitchActivePlanRequested>(_onSwitchActivePlan);
    on<InviteMemberRequested>(_onInviteMember);
    on<AcceptInviteRequested>(_onAcceptInvite);
    on<DeclineInviteRequested>(_onDeclineInvite);
    on<LeaveSharedPlanRequested>(_onLeavePlan);
  }

  Future<void> _onStarted(
    SharedPlansStarted event,
    Emitter<SharedPlansState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearErrorMessage: true));

    await _plansSub?.cancel();
    _plansSub = watchMySharedPlans().listen(
      (plans) => add(SharedPlansListUpdated(plans)),
    );

    await _invitesSub?.cancel();
    _invitesSub = watchPendingInvites().listen(
      (invites) => add(PendingInvitesUpdated(invites)),
    );

    final result = await getActivePlanId();
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        errorMessage: _mapFailure(failure),
        actionCounter: state.actionCounter + 1,
      )),
      (planId) => emit(state.copyWith(
        isLoading: false,
        activePlanId: planId,
        clearActivePlanId: planId == null,
      )),
    );
  }

  void _onPlansUpdated(
    SharedPlansListUpdated event,
    Emitter<SharedPlansState> emit,
  ) {
    emit(state.copyWith(sharedPlans: List<MealPlan>.from(event.plans)));
  }

  void _onInvitesUpdated(
    PendingInvitesUpdated event,
    Emitter<SharedPlansState> emit,
  ) {
    emit(state.copyWith(pendingInvites: List<PlanInvite>.from(event.invites)));
  }

  Future<void> _onCreateSharedPlan(
    CreateSharedPlanRequested event,
    Emitter<SharedPlansState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearSuccessMessage: true,
      clearErrorMessage: true,
    ));

    final result = await createSharedPlan(event.name);
    result.fold(
      (failure) => emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _mapFailure(failure),
        actionCounter: state.actionCounter + 1,
      )),
      (plan) => emit(state.copyWith(
        isSubmitting: false,
        activePlanId: plan.id,
        successMessage: 'Created & switched to "${plan.name}"',
        actionCounter: state.actionCounter + 1,
        shouldReloadPlanner: true,
      )),
    );
  }

  Future<void> _onSwitchActivePlan(
    SwitchActivePlanRequested event,
    Emitter<SharedPlansState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearSuccessMessage: true,
      clearErrorMessage: true,
    ));

    final result = await setActivePlanId(event.planId);
    result.fold(
      (failure) => emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _mapFailure(failure),
        actionCounter: state.actionCounter + 1,
      )),
      (_) => emit(state.copyWith(
        isSubmitting: false,
        activePlanId: event.planId,
        clearActivePlanId: event.planId == null,
        successMessage: event.planId == null
            ? 'Switched to Personal Plan'
            : 'Switched active meal plan',
        actionCounter: state.actionCounter + 1,
        shouldReloadPlanner: true,
      )),
    );
  }

  Future<void> _onInviteMember(
    InviteMemberRequested event,
    Emitter<SharedPlansState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearSuccessMessage: true,
      clearErrorMessage: true,
    ));

    final result = await inviteMemberToPlan(
      plan: event.plan,
      toEmail: event.toEmail,
    );
    result.fold(
      (failure) => emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _mapFailure(failure),
        actionCounter: state.actionCounter + 1,
      )),
      (_) => emit(state.copyWith(
        isSubmitting: false,
        successMessage: 'Invite sent to ${event.toEmail.trim().toLowerCase()}',
        actionCounter: state.actionCounter + 1,
      )),
    );
  }

  Future<void> _onAcceptInvite(
    AcceptInviteRequested event,
    Emitter<SharedPlansState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearSuccessMessage: true,
      clearErrorMessage: true,
    ));

    final result = await acceptPlanInvite(event.invite);
    result.fold(
      (failure) => emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _mapFailure(failure),
        actionCounter: state.actionCounter + 1,
      )),
      (_) => emit(state.copyWith(
        isSubmitting: false,
        activePlanId: event.invite.planId,
        successMessage: 'Joined "${event.invite.planName}"',
        actionCounter: state.actionCounter + 1,
        shouldReloadPlanner: true,
      )),
    );
  }

  Future<void> _onDeclineInvite(
    DeclineInviteRequested event,
    Emitter<SharedPlansState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearSuccessMessage: true,
      clearErrorMessage: true,
    ));

    final result = await declinePlanInvite(event.invite);
    result.fold(
      (failure) => emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _mapFailure(failure),
        actionCounter: state.actionCounter + 1,
      )),
      (_) => emit(state.copyWith(
        isSubmitting: false,
        successMessage: 'Declined invite to "${event.invite.planName}"',
        actionCounter: state.actionCounter + 1,
      )),
    );
  }

  Future<void> _onLeavePlan(
    LeaveSharedPlanRequested event,
    Emitter<SharedPlansState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearSuccessMessage: true,
      clearErrorMessage: true,
    ));

    final result = await leaveSharedPlan(event.plan);
    result.fold(
      (failure) => emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _mapFailure(failure),
        actionCounter: state.actionCounter + 1,
      )),
      (_) => emit(state.copyWith(
        isSubmitting: false,
        clearActivePlanId: true,
        successMessage: 'Switched back to Personal Plan',
        actionCounter: state.actionCounter + 1,
        shouldReloadPlanner: true,
      )),
    );
  }

  String _mapFailure(Failure failure) {
    if (failure is NetworkFailure) {
      return 'No internet connection. Please check your network.';
    }
    if (failure is AuthFailure) {
      return failure.message;
    }
    if (failure is ServerFailure) {
      return 'Firestore request failed. Please try again.';
    }
    return 'An unexpected error occurred. Please try again.';
  }

  @override
  Future<void> close() {
    _plansSub?.cancel();
    _invitesSub?.cancel();
    return super.close();
  }
}
