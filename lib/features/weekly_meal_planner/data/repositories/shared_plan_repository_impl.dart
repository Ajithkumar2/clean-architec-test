import 'package:cchelper/core/failures.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/meal_plan.dart';
import '../../domain/entities/plan_invite.dart';
import '../../domain/repositories/shared_plan_repository.dart';
import '../datasources/shared_plan_remote_datasource.dart';

@LazySingleton(as: SharedPlanRepository)
class SharedPlanRepositoryImpl implements SharedPlanRepository {
  final SharedPlanRemoteDataSource remoteDataSource;

  SharedPlanRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, String?>> getActivePlanId() async {
    try {
      return Right(await remoteDataSource.getActivePlanId());
    } on AuthFailure catch (e) {
      return Left(e);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> setActivePlanId(String? planId) async {
    try {
      await remoteDataSource.setActivePlanId(planId);
      return const Right(null);
    } on AuthFailure catch (e) {
      return Left(e);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Stream<List<MealPlan>> watchMySharedPlans() =>
      remoteDataSource.watchMySharedPlans();

  @override
  Stream<List<PlanInvite>> watchPendingInvites() =>
      remoteDataSource.watchPendingInvites();

  @override
  Future<Either<Failure, MealPlan>> createSharedPlan(String name) async {
    try {
      return Right(await remoteDataSource.createSharedPlan(name));
    } on AuthFailure catch (e) {
      return Left(e);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> inviteMember({
    required MealPlan plan,
    required String toEmail,
  }) async {
    try {
      await remoteDataSource.inviteMember(plan: plan, toEmail: toEmail);
      return const Right(null);
    } on AuthFailure catch (e) {
      return Left(e);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> acceptInvite(PlanInvite invite) async {
    try {
      await remoteDataSource.acceptInvite(invite);
      return const Right(null);
    } on AuthFailure catch (e) {
      return Left(e);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> declineInvite(PlanInvite invite) async {
    try {
      await remoteDataSource.declineInvite(invite);
      return const Right(null);
    } on AuthFailure catch (e) {
      return Left(e);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> leaveSharedPlan(MealPlan plan) async {
    try {
      await remoteDataSource.leaveSharedPlan(plan);
      return const Right(null);
    } on AuthFailure catch (e) {
      return Left(e);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  Failure _mapFirebaseException(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
      case 'network-request-failed':
        return NetworkFailure();
      case 'permission-denied':
      case 'unauthenticated':
        return AuthFailure(
          e.message ?? 'You do not have permission to perform this action.',
        );
      default:
        return ServerFailure();
    }
  }
}
