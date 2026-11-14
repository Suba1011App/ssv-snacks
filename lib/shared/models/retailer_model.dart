import 'package:cloud_firestore/cloud_firestore.dart';

enum RetailerStatus {
  pending,
  active,
  inactive;

  static RetailerStatus fromString(String value) =>
      RetailerStatus.values.firstWhere((e) => e.name == value);
}

class Retailer {
  final String id;
  final String shopName;
  final String ownerName;
  final String phone;
  final String? gstin;
  final String address;
  final String area;
  final String state;
  final String repId;
  final RetailerStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Retailer({
    required this.id,
    required this.shopName,
    required this.ownerName,
    required this.phone,
    this.gstin,
    required this.address,
    required this.area,
    required this.state,
    required this.repId,
    this.status = RetailerStatus.pending,
    required this.createdAt,
    required this.updatedAt,
  });

  Retailer copyWith({
    String? id,
    String? shopName,
    String? ownerName,
    String? phone,
    String? gstin,
    String? address,
    String? area,
    String? state,
    String? repId,
    RetailerStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Retailer(
      id: id ?? this.id,
      shopName: shopName ?? this.shopName,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      gstin: gstin ?? this.gstin,
      address: address ?? this.address,
      area: area ?? this.area,
      state: state ?? this.state,
      repId: repId ?? this.repId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Retailer.fromJson(Map<String, dynamic> json) {
    return Retailer(
      id: json['id'] as String,
      shopName: json['shopName'] as String,
      ownerName: json['ownerName'] as String,
      phone: json['phone'] as String,
      gstin: json['gstin'] as String?,
      address: json['address'] as String,
      area: json['area'] as String,
      state: json['state'] as String,
      repId: json['repId'] as String? ?? '',
      status: RetailerStatus.fromString(json['status'] as String? ?? 'pending'),
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopName': shopName,
      'ownerName': ownerName,
      'phone': phone,
      if (gstin != null) 'gstin': gstin,
      'address': address,
      'area': area,
      'state': state,
      'repId': repId,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Retailer.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Retailer.fromJson({'id': doc.id, ...data});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson()..remove('id');
    json['createdAt'] = Timestamp.fromDate(createdAt);
    json['updatedAt'] = Timestamp.fromDate(updatedAt);
    return json;
  }
}

DateTime _parseDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.parse(value);
  return DateTime.now();
}
