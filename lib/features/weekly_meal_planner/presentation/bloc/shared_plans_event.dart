import 'package:equatable/equatable.dart';
import '../../domain/entities/meal_plan.dart';
import '../../domain/entities/plan_invite.dart';

abstract class SharedPlansEvent extends Equatable {
  const SharedPlansEvent();

  @override
  List<Object?> get props => [];
}

class SharedPlansStarted extends SharedPlansEvent {
  const SharedPlansStarted();
}

class SharedPlansListUpdated extends SharedPlansEvent {
  final List<MealPlan> plans;

  const SharedPlansListUpdated(this.plans);

  @override
  List<Object?> get props => [plans];
}

class PendingInvitesUpdated extends SharedPlansEvent {
  final List<PlanInvite> invites;

  const PendingInvitesUpdated(this.invites);

  @override
  List<Object?> get props => [invites];
}

class CreateSharedPlanRequested extends SharedPlansEvent {
  final String name;

  const CreateSharedPlanRequested(this.name);

  @override
  List<Object?> get props => [name];
}

class SwitchActivePlanRequested extends SharedPlansEvent {
  final String? planId;

  const SwitchActivePlanRequested(this.planId);

  @override
  List<Object?> get props => [planId];
}

class InviteMemberRequested extends SharedPlansEvent {
  final MealPlan plan;
  final String toEmail;

  const InviteMemberRequested({
    required this.plan,
    required this.toEmail,
  });

  @override
  List<Object?> get props => [plan, toEmail];
}

class AcceptInviteRequested extends SharedPlansEvent {
  final PlanInvite invite;

  const AcceptInviteRequested(this.invite);

  @override
  List<Object?> get props => [invite];
}

class DeclineInviteRequested extends SharedPlansEvent {
  final PlanInvite invite;

  const DeclineInviteRequested(this.invite);

  @override
  List<Object?> get props => [invite];
}

class LeaveSharedPlanRequested extends SharedPlansEvent {
  final MealPlan plan;

  const LeaveSharedPlanRequested(this.plan);

  @override
  List<Object?> get props => [plan];
}
