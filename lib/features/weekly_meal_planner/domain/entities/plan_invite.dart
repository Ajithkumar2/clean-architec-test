import 'package:equatable/equatable.dart';

enum PlanInviteStatus {
  pending,
  accepted,
  declined;

  static PlanInviteStatus fromString(String value) {
    return PlanInviteStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PlanInviteStatus.pending,
    );
  }
}

class PlanInvite extends Equatable {
  final String id;
  final String planId;
  final String planName;
  final String fromUid;
  final String fromEmail;
  final String? fromDisplayName;
  final String toEmail;
  final PlanInviteStatus status;

  const PlanInvite({
    required this.id,
    required this.planId,
    required this.planName,
    required this.fromUid,
    required this.fromEmail,
    this.fromDisplayName,
    required this.toEmail,
    required this.status,
  });

  @override
  List<Object?> get props => [
        id,
        planId,
        planName,
        fromUid,
        fromEmail,
        fromDisplayName,
        toEmail,
        status,
      ];
}
