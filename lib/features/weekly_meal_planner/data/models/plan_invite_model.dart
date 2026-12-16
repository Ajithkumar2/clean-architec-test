import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/plan_invite.dart';

class PlanInviteModel extends PlanInvite {
  const PlanInviteModel({
    required super.id,
    required super.planId,
    required super.planName,
    required super.fromUid,
    required super.fromEmail,
    super.fromDisplayName,
    required super.toEmail,
    required super.status,
  });

  factory PlanInviteModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return PlanInviteModel(
      id: doc.id,
      planId: data['planId'] as String? ?? '',
      planName: data['planName'] as String? ?? '',
      fromUid: data['fromUid'] as String? ?? '',
      fromEmail: data['fromEmail'] as String? ?? '',
      fromDisplayName: data['fromDisplayName'] as String?,
      toEmail: data['toEmail'] as String? ?? '',
      status: PlanInviteStatus.fromString(
        data['status'] as String? ?? 'pending',
      ),
    );
  }
}
