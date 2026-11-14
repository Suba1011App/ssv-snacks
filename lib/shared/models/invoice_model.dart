import 'package:cloud_firestore/cloud_firestore.dart';
import 'order_model.dart';

class Invoice {
  final String id;
  final String invoiceNo;
  final String orderId;
  final String financialYear;
  final String pdfUrl;
  final DateTime issuedAt;
  final OrderTotals totals;

  const Invoice({
    required this.id,
    required this.invoiceNo,
    required this.orderId,
    required this.financialYear,
    required this.pdfUrl,
    required this.issuedAt,
    required this.totals,
  });

  Invoice copyWith({
    String? id,
    String? invoiceNo,
    String? orderId,
    String? financialYear,
    String? pdfUrl,
    DateTime? issuedAt,
    OrderTotals? totals,
  }) {
    return Invoice(
      id: id ?? this.id,
      invoiceNo: invoiceNo ?? this.invoiceNo,
      orderId: orderId ?? this.orderId,
      financialYear: financialYear ?? this.financialYear,
      pdfUrl: pdfUrl ?? this.pdfUrl,
      issuedAt: issuedAt ?? this.issuedAt,
      totals: totals ?? this.totals,
    );
  }

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'] as String,
      invoiceNo: json['invoiceNo'] as String,
      orderId: json['orderId'] as String,
      financialYear: json['financialYear'] as String,
      pdfUrl: json['pdfUrl'] as String,
      issuedAt: _parseDateTime(json['issuedAt']),
      totals: OrderTotals.fromJson(json['totals'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceNo': invoiceNo,
      'orderId': orderId,
      'financialYear': financialYear,
      'pdfUrl': pdfUrl,
      'issuedAt': issuedAt.toIso8601String(),
      'totals': totals.toJson(),
    };
  }

  factory Invoice.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Invoice.fromJson({'id': doc.id, ...data});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson()..remove('id');
    json['issuedAt'] = Timestamp.fromDate(issuedAt);
    return json;
  }
}

DateTime _parseDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.parse(value);
  return DateTime.now();
}
