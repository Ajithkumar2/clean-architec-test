import 'package:cchelper/core/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../entities/meal_plan.dart';
import '../entities/plan_invite.dart';
import '../repositories/shared_plan_repository.dart';

@lazySingleton
class GetActivePlanId {
  final SharedPlanRepository repository;
  GetActivePlanId(this.repository);
  Future<Either<Failure, String?>> call() => repository.getActivePlanId();
}

@lazySingleton
class SetActivePlanId {
  final SharedPlanRepository repository;
  SetActivePlanId(this.repository);
  Future<Either<Failure, void>> call(String? planId) =>
      repository.setActivePlanId(planId);
}

@lazySingleton
class WatchMySharedPlans {
  final SharedPlanRepository repository;
  WatchMySharedPlans(this.repository);
  Stream<List<MealPlan>> call() => repository.watchMySharedPlans();
}

@lazySingleton
class WatchPendingInvites {
  final SharedPlanRepository repository;
  WatchPendingInvites(this.repository);
  Stream<List<PlanInvite>> call() => repository.watchPendingInvites();
}

@lazySingleton
class CreateSharedPlan {
  final SharedPlanRepository repository;
  CreateSharedPlan(this.repository);
  Future<Either<Failure, MealPlan>> call(String name) =>
      repository.createSharedPlan(name);
}

@lazySingleton
class InviteMemberToPlan {
  final SharedPlanRepository repository;
  InviteMemberToPlan(this.repository);
  Future<Either<Failure, void>> call({
    required MealPlan plan,
    required String toEmail,
  }) =>
      repository.inviteMember(plan: plan, toEmail: toEmail);
}

@lazySingleton
class AcceptPlanInvite {
  final SharedPlanRepository repository;
  AcceptPlanInvite(this.repository);
  Future<Either<Failure, void>> call(PlanInvite invite) =>
      repository.acceptInvite(invite);
}

@lazySingleton
class DeclinePlanInvite {
  final SharedPlanRepository repository;
  DeclinePlanInvite(this.repository);
  Future<Either<Failure, void>> call(PlanInvite invite) =>
      repository.declineInvite(invite);
}

@lazySingleton
class LeaveSharedPlan {
  final SharedPlanRepository repository;
  LeaveSharedPlan(this.repository);
  Future<Either<Failure, void>> call(MealPlan plan) =>
      repository.leaveSharedPlan(plan);
}
