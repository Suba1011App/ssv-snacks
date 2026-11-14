import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole {
  owner,
  rep,
  retailer;

  static UserRole fromString(String value) =>
      UserRole.values.firstWhere((e) => e.name == value);
}

class AppUser {
  final String uid;
  final UserRole role;
  final String name;
  final String phone;
  final bool active;
  final String? repId;
  final String? retailerId;

  const AppUser({
    required this.uid,
    required this.role,
    required this.name,
    required this.phone,
    this.active = true,
    this.repId,
    this.retailerId,
  });

  AppUser copyWith({
    String? uid,
    UserRole? role,
    String? name,
    String? phone,
    bool? active,
    String? repId,
    String? retailerId,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      role: role ?? this.role,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      active: active ?? this.active,
      repId: repId ?? this.repId,
      retailerId: retailerId ?? this.retailerId,
    );
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      uid: json['uid'] as String,
      role: UserRole.fromString(json['role'] as String),
      name: json['name'] as String,
      phone: json['phone'] as String,
      active: json['active'] as bool? ?? true,
      repId: json['repId'] as String?,
      retailerId: json['retailerId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'role': role.name,
      'name': name,
      'phone': phone,
      'active': active,
      if (repId != null) 'repId': repId,
      if (retailerId != null) 'retailerId': retailerId,
    };
  }

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser.fromJson({'uid': doc.id, ...data});
  }

  Map<String, dynamic> toFirestore() => toJson()..remove('uid');
}
