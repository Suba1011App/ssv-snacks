import 'package:cloud_firestore/cloud_firestore.dart';

class Category {
  final String id;
  final String name;
  final int sortOrder;
  final bool active;

  const Category({
    required this.id,
    required this.name,
    this.sortOrder = 0,
    this.active = true,
  });

  Category copyWith({
    String? id,
    String? name,
    int? sortOrder,
    bool? active,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      active: active ?? this.active,
    );
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      sortOrder: json['sortOrder'] as int? ?? 0,
      active: json['active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sortOrder': sortOrder,
      'active': active,
    };
  }

  factory Category.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Category.fromJson({'id': doc.id, ...data});
  }

  Map<String, dynamic> toFirestore() => toJson()..remove('id');
}
