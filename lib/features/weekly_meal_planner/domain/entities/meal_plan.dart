import 'package:equatable/equatable.dart';

class MealPlanMember extends Equatable {
  final String uid;
  final String? displayName;
  final String email;

  const MealPlanMember({
    required this.uid,
    this.displayName,
    required this.email,
  });

  @override
  List<Object?> get props => [uid, displayName, email];
}

class MealPlan extends Equatable {
  final String id;
  final String name;
  final String ownerUid;
  final List<String> memberUids;
  final List<MealPlanMember> members;

  const MealPlan({
    required this.id,
    required this.name,
    required this.ownerUid,
    required this.memberUids,
    required this.members,
  });

  @override
  List<Object?> get props => [id, name, ownerUid, memberUids, members];
}
