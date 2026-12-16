import 'package:cchelper/core/failures.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/meal_plan.dart';
import '../../domain/entities/plan_invite.dart';
import '../models/meal_plan_model.dart';
import '../models/plan_invite_model.dart';

abstract class SharedPlanRemoteDataSource {
  Future<String?> getActivePlanId();
  Future<void> setActivePlanId(String? planId);
  Stream<List<MealPlanModel>> watchMySharedPlans();
  Stream<List<PlanInviteModel>> watchPendingInvites();
  Future<MealPlanModel> createSharedPlan(String name);
  Future<void> inviteMember({
    required MealPlan plan,
    required String toEmail,
  });
  Future<void> acceptInvite(PlanInvite invite);
  Future<void> declineInvite(PlanInvite invite);
  Future<void> leaveSharedPlan(MealPlan plan);
}

@LazySingleton(as: SharedPlanRemoteDataSource)
class SharedPlanRemoteDataSourceImpl implements SharedPlanRemoteDataSource {
  final FirebaseFirestore _firestore;
  final AuthRepository _authRepository;

  SharedPlanRemoteDataSourceImpl(this._firestore, this._authRepository);

  Future<AppUser> _requireUser() async {
    final result = await _authRepository.getCurrentUser();
    return result.fold(
      (failure) => throw AuthFailure('Unable to verify signed-in user.'),
      (user) {
        if (user == null || user.uid.isEmpty) {
          throw AuthFailure('You must be signed in to manage shared plans.');
        }
        return user;
      },
    );
  }

  @override
  Future<String?> getActivePlanId() async {
    final user = await _requireUser();
    final doc = await _firestore.collection('users').doc(user.uid).get();
    final planId = doc.data()?['activePlanId'] as String?;
    return (planId == null || planId.isEmpty) ? null : planId;
  }

  @override
  Future<void> setActivePlanId(String? planId) async {
    final user = await _requireUser();
    await _firestore.collection('users').doc(user.uid).set(
      {
        'activePlanId': planId,
        'lastLoginAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Stream<List<MealPlanModel>> watchMySharedPlans() {
    return _authRepository.authStateChanges.asyncExpand((user) {
      if (user == null || user.uid.isEmpty) {
        return Stream.value(const <MealPlanModel>[]);
      }
      return _firestore
          .collection('meal_plans')
          .where('memberUids', arrayContains: user.uid)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs.map(MealPlanModel.fromFirestore).toList(),
          );
    });
  }

  @override
  Stream<List<PlanInviteModel>> watchPendingInvites() {
    return _authRepository.authStateChanges.asyncExpand((user) {
      final email = user?.email?.trim().toLowerCase();
      if (email == null || email.isEmpty) {
        return Stream.value(const <PlanInviteModel>[]);
      }
      return _firestore
          .collection('plan_invites')
          .where('toEmail', isEqualTo: email)
          .where('status', isEqualTo: 'pending')
          .snapshots()
          .map(
            (snapshot) =>
                snapshot.docs.map(PlanInviteModel.fromFirestore).toList(),
          );
    });
  }

  @override
  Future<MealPlanModel> createSharedPlan(String name) async {
    final user = await _requireUser();
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw AuthFailure('Plan name cannot be empty.');
    }

    final docRef = _firestore.collection('meal_plans').doc();
    final batch = _firestore.batch();

    batch.set(docRef, {
      'name': trimmedName,
      'ownerUid': user.uid,
      'memberUids': [user.uid],
      'memberInfo': {
        user.uid: {
          'displayName': user.displayName,
          'email': user.email ?? '',
        },
      },
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    batch.set(
      _firestore.collection('users').doc(user.uid),
      {
        'activePlanId': docRef.id,
        'lastLoginAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    await batch.commit();

    return MealPlanModel(
      id: docRef.id,
      name: trimmedName,
      ownerUid: user.uid,
      memberUids: [user.uid],
      members: [
        MealPlanMember(
          uid: user.uid,
          displayName: user.displayName,
          email: user.email ?? '',
        ),
      ],
    );
  }

  @override
  Future<void> inviteMember({
    required MealPlan plan,
    required String toEmail,
  }) async {
    final user = await _requireUser();
    final normalizedEmail = toEmail.trim().toLowerCase();
    if (normalizedEmail.isEmpty) {
      throw AuthFailure('Email address cannot be empty.');
    }
    if (user.email?.trim().toLowerCase() == normalizedEmail) {
      throw AuthFailure('You are already a member of this plan.');
    }

    final inviteId = '${plan.id}_$normalizedEmail';
    await _firestore.collection('plan_invites').doc(inviteId).set({
      'planId': plan.id,
      'planName': plan.name,
      'fromUid': user.uid,
      'fromEmail': user.email ?? '',
      'fromDisplayName': user.displayName,
      'toEmail': normalizedEmail,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> acceptInvite(PlanInvite invite) async {
    final user = await _requireUser();
    final planRef = _firestore.collection('meal_plans').doc(invite.planId);
    final inviteRef = _firestore.collection('plan_invites').doc(invite.id);
    final userRef = _firestore.collection('users').doc(user.uid);

    final batch = _firestore.batch();
    batch.update(planRef, {
      'memberUids': FieldValue.arrayUnion([user.uid]),
      'memberInfo.${user.uid}': {
        'displayName': user.displayName,
        'email': user.email ?? '',
      },
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.update(inviteRef, {
      'status': 'accepted',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      userRef,
      {
        'activePlanId': invite.planId,
        'lastLoginAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    await batch.commit();
  }

  @override
  Future<void> declineInvite(PlanInvite invite) async {
    await _requireUser();
    await _firestore.collection('plan_invites').doc(invite.id).update({
      'status': 'declined',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> leaveSharedPlan(MealPlan plan) async {
    final user = await _requireUser();
    final planRef = _firestore.collection('meal_plans').doc(plan.id);
    final userRef = _firestore.collection('users').doc(user.uid);

    final batch = _firestore.batch();
    if (plan.ownerUid == user.uid) {
      batch.delete(planRef);
    } else {
      batch.update(planRef, {
        'memberUids': FieldValue.arrayRemove([user.uid]),
        'memberInfo.${user.uid}': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    batch.set(
      userRef,
      {
        'activePlanId': null,
        'lastLoginAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    await batch.commit();
  }
}
