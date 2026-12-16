import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/meal_plan.dart';

class MealPlanModel extends MealPlan {
  const MealPlanModel({
    required super.id,
    required super.name,
    required super.ownerUid,
    required super.memberUids,
    required super.members,
  });

  factory MealPlanModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final memberUids = (data['memberUids'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();
    final rawInfo =
        data['memberInfo'] as Map<String, dynamic>? ?? <String, dynamic>{};

    final members = memberUids.map((uid) {
      final info = rawInfo[uid] as Map<String, dynamic>?;
      return MealPlanMember(
        uid: uid,
        displayName: info?['displayName'] as String?,
        email: (info?['email'] as String?) ?? '',
      );
    }).toList();

    return MealPlanModel(
      id: doc.id,
      name: data['name'] as String? ?? 'Shared Plan',
      ownerUid: data['ownerUid'] as String? ?? '',
      memberUids: memberUids,
      members: members,
    );
  }
}
