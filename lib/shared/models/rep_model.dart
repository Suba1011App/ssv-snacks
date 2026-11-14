import 'package:cloud_firestore/cloud_firestore.dart';

class Rep {
  final String id;
  final String name;
  final String phone;
  final String uid;
  final bool active;
  final DateTime createdAt;

  const Rep({
    required this.id,
    required this.name,
    required this.phone,
    required this.uid,
    this.active = true,
    required this.createdAt,
  });

  Rep copyWith({
    String? id,
    String? name,
    String? phone,
    String? uid,
    bool? active,
    DateTime? createdAt,
  }) {
    return Rep(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      uid: uid ?? this.uid,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory Rep.fromJson(Map<String, dynamic> json) {
    return Rep(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      uid: json['uid'] as String,
      active: json['active'] as bool? ?? true,
      createdAt: _parseDateTime(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'uid': uid,
      'active': active,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Rep.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Rep.fromJson({'id': doc.id, ...data});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson()..remove('id');
    json['createdAt'] = Timestamp.fromDate(createdAt);
    return json;
  }
}

DateTime _parseDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.parse(value);
  return DateTime.now();
}
