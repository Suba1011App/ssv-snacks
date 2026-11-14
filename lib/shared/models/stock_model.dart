import 'package:cloud_firestore/cloud_firestore.dart';

class Stock {
  final String stockKey;
  final int onHand;
  final int reserved;
  final int lowStockLevel;

  const Stock({
    required this.stockKey,
    this.onHand = 0,
    this.reserved = 0,
    this.lowStockLevel = 10,
  });

  int get available => onHand - reserved;

  bool get isLowStock => available > 0 && available <= lowStockLevel;

  bool get isOutOfStock => available <= 0;

  bool get isInStock => available > lowStockLevel;

  String get productId => stockKey.split('_').first;

  String get variantId => stockKey.split('_').last;

  Stock copyWith({
    String? stockKey,
    int? onHand,
    int? reserved,
    int? lowStockLevel,
  }) {
    return Stock(
      stockKey: stockKey ?? this.stockKey,
      onHand: onHand ?? this.onHand,
      reserved: reserved ?? this.reserved,
      lowStockLevel: lowStockLevel ?? this.lowStockLevel,
    );
  }

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      stockKey: json['stockKey'] as String,
      onHand: json['onHand'] as int? ?? 0,
      reserved: json['reserved'] as int? ?? 0,
      lowStockLevel: json['lowStockLevel'] as int? ?? 10,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stockKey': stockKey,
      'onHand': onHand,
      'reserved': reserved,
      'lowStockLevel': lowStockLevel,
    };
  }

  factory Stock.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Stock.fromJson({'stockKey': doc.id, ...data});
  }

  Map<String, dynamic> toFirestore() => toJson()..remove('stockKey');
}
