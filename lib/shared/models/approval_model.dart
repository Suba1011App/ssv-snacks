enum ApprovalState { requested, approved, rejected }

extension ApprovalStateExt on ApprovalState {
  String get label => switch (this) {
    ApprovalState.requested => 'Requested',
    ApprovalState.approved => 'Approved',
    ApprovalState.rejected => 'Rejected',
  };
}

class Approval {
  final String id;
  final String ritmId;
  final String approver;
  final ApprovalState state;
  final String? comments;
  final DateTime createdAt;
  final DateTime? decidedAt;

  const Approval({
    required this.id,
    required this.ritmId,
    required this.approver,
    required this.state,
    this.comments,
    required this.createdAt,
    this.decidedAt,
  });

  Approval copyWith({
    ApprovalState? state,
    String? comments,
    DateTime? decidedAt,
  }) {
    return Approval(
      id: id,
      ritmId: ritmId,
      approver: approver,
      state: state ?? this.state,
      comments: comments ?? this.comments,
      createdAt: createdAt,
      decidedAt: decidedAt ?? this.decidedAt,
    );
  }
}
