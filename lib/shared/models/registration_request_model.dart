enum RegistrationStatus {
  pending,
  approved,
  rejected;

  String get label => switch (this) {
    RegistrationStatus.pending => 'Pending',
    RegistrationStatus.approved => 'Approved',
    RegistrationStatus.rejected => 'Rejected',
  };
}

class RegistrationRequest {
  final String id;
  final String name;
  final String phone;
  final String shopName;
  final String address;
  final String area;
  final String state;
  final String? gstin;
  final RegistrationStatus status;
  final DateTime createdAt;
  final DateTime? decidedAt;
  final String? decisionNote;

  const RegistrationRequest({
    required this.id,
    required this.name,
    required this.phone,
    required this.shopName,
    required this.address,
    required this.area,
    required this.state,
    this.gstin,
    this.status = RegistrationStatus.pending,
    required this.createdAt,
    this.decidedAt,
    this.decisionNote,
  });

  RegistrationRequest copyWith({
    String? id,
    String? name,
    String? phone,
    String? shopName,
    String? address,
    String? area,
    String? state,
    String? gstin,
    RegistrationStatus? status,
    DateTime? createdAt,
    DateTime? decidedAt,
    String? decisionNote,
  }) {
    return RegistrationRequest(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      shopName: shopName ?? this.shopName,
      address: address ?? this.address,
      area: area ?? this.area,
      state: state ?? this.state,
      gstin: gstin ?? this.gstin,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      decidedAt: decidedAt ?? this.decidedAt,
      decisionNote: decisionNote ?? this.decisionNote,
    );
  }
}
