import 'package:cloud_firestore/cloud_firestore.dart';

class PriceHistory {
  final String id;
  final String productId;
  final String variantId;
  final double oldPrice;
  final double newPrice;
  final String byUid;
  final DateTime at;

  const PriceHistory({
    required this.id,
    required this.productId,
    required this.variantId,
    required this.oldPrice,
    required this.newPrice,
    required this.byUid,
    required this.at,
  });

  PriceHistory copyWith({
    String? id,
    String? productId,
    String? variantId,
    double? oldPrice,
    double? newPrice,
    String? byUid,
    DateTime? at,
  }) {
    return PriceHistory(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      variantId: variantId ?? this.variantId,
      oldPrice: oldPrice ?? this.oldPrice,
      newPrice: newPrice ?? this.newPrice,
      byUid: byUid ?? this.byUid,
      at: at ?? this.at,
    );
  }

  factory PriceHistory.fromJson(Map<String, dynamic> json) {
    return PriceHistory(
      id: json['id'] as String,
      productId: json['productId'] as String,
      variantId: json['variantId'] as String,
      oldPrice: (json['oldPrice'] as num).toDouble(),
      newPrice: (json['newPrice'] as num).toDouble(),
      byUid: json['byUid'] as String,
      at: _parseDateTime(json['at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'variantId': variantId,
      'oldPrice': oldPrice,
      'newPrice': newPrice,
      'byUid': byUid,
      'at': at.toIso8601String(),
    };
  }

  factory PriceHistory.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PriceHistory.fromJson({'id': doc.id, ...data});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson()..remove('id');
    json['at'] = Timestamp.fromDate(at);
    return json;
  }
}

DateTime _parseDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.parse(value);
  return DateTime.now();
}
