import 'package:cchelper/core/failures.dart';
import 'package:dartz/dartz.dart';
import '../entities/meal_plan.dart';
import '../entities/plan_invite.dart';

abstract class SharedPlanRepository {
  Future<Either<Failure, String?>> getActivePlanId();
  Future<Either<Failure, void>> setActivePlanId(String? planId);
  Stream<List<MealPlan>> watchMySharedPlans();
  Stream<List<PlanInvite>> watchPendingInvites();
  Future<Either<Failure, MealPlan>> createSharedPlan(String name);
  Future<Either<Failure, void>> inviteMember({
    required MealPlan plan,
    required String toEmail,
  });
  Future<Either<Failure, void>> acceptInvite(PlanInvite invite);
  Future<Either<Failure, void>> declineInvite(PlanInvite invite);
  Future<Either<Failure, void>> leaveSharedPlan(MealPlan plan);
}
