import 'package:cloud_firestore/cloud_firestore.dart';

class UserGroup {
  final String id;
  final String name;
  final String description;
  final String type; // 'role' or 'department'
  final bool active;

  const UserGroup({
    required this.id,
    required this.name,
    required this.description,
    this.type = 'role',
    this.active = true,
  });

  UserGroup copyWith({
    String? id,
    String? name,
    String? description,
    String? type,
    bool? active,
  }) {
    return UserGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      active: active ?? this.active,
    );
  }

  factory UserGroup.fromJson(Map<String, dynamic> json) {
    return UserGroup(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      type: json['type'] as String? ?? 'role',
      active: json['active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type,
      'active': active,
    };
  }

  factory UserGroup.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserGroup.fromJson({'id': doc.id, ...data});
  }

  Map<String, dynamic> toFirestore() => toJson()..remove('id');
}

class UserGroupMember {
  final String id;
  final String userId;
  final String groupId;

  const UserGroupMember({
    required this.id,
    required this.userId,
    required this.groupId,
  });

  factory UserGroupMember.fromJson(Map<String, dynamic> json) {
    return UserGroupMember(
      id: json['id'] as String,
      userId: json['userId'] as String,
      groupId: json['groupId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'groupId': groupId,
    };
  }

  factory UserGroupMember.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserGroupMember.fromJson({'id': doc.id, ...data});
  }

  Map<String, dynamic> toFirestore() => toJson()..remove('id');
}
