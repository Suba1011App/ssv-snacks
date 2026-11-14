import 'package:cloud_firestore/cloud_firestore.dart';

enum MovementType {
  stockIn,
  reserve,
  release,
  dispatch,
  adjust;

  static MovementType fromString(String value) =>
      MovementType.values.firstWhere(
        (e) => e.name == value,
        orElse: () => MovementType.adjust,
      );

  String get label {
    switch (this) {
      case MovementType.stockIn:
        return 'Stock In';
      case MovementType.reserve:
        return 'Reserve';
      case MovementType.release:
        return 'Release';
      case MovementType.dispatch:
        return 'Dispatch';
      case MovementType.adjust:
        return 'Adjustment';
    }
  }
}

class StockMovement {
  final String id;
  final String stockKey;
  final MovementType type;
  final int qty;
  final String? refOrderId;
  final String reason;
  final String byUid;
  final DateTime at;

  const StockMovement({
    required this.id,
    required this.stockKey,
    required this.type,
    required this.qty,
    this.refOrderId,
    required this.reason,
    required this.byUid,
    required this.at,
  });

  StockMovement copyWith({
    String? id,
    String? stockKey,
    MovementType? type,
    int? qty,
    String? refOrderId,
    String? reason,
    String? byUid,
    DateTime? at,
  }) {
    return StockMovement(
      id: id ?? this.id,
      stockKey: stockKey ?? this.stockKey,
      type: type ?? this.type,
      qty: qty ?? this.qty,
      refOrderId: refOrderId ?? this.refOrderId,
      reason: reason ?? this.reason,
      byUid: byUid ?? this.byUid,
      at: at ?? this.at,
    );
  }

  factory StockMovement.fromJson(Map<String, dynamic> json) {
    return StockMovement(
      id: json['id'] as String,
      stockKey: json['stockKey'] as String,
      type: MovementType.fromString(json['type'] as String),
      qty: json['qty'] as int,
      refOrderId: json['refOrderId'] as String?,
      reason: json['reason'] as String,
      byUid: json['byUid'] as String,
      at: _parseDateTime(json['at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stockKey': stockKey,
      'type': type.name,
      'qty': qty,
      if (refOrderId != null) 'refOrderId': refOrderId,
      'reason': reason,
      'byUid': byUid,
      'at': at.toIso8601String(),
    };
  }

  factory StockMovement.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StockMovement.fromJson({'id': doc.id, ...data});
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
