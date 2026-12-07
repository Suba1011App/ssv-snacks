import 'package:cloud_firestore/cloud_firestore.dart';

enum OrderStatus {
  placed,
  confirmed,
  packed,
  dispatched,
  delivered,
  cancelled;

  static OrderStatus fromString(String value) =>
      OrderStatus.values.firstWhere(
        (e) => e.name == value,
        orElse: () => OrderStatus.placed,
      );

  String get label {
    switch (this) {
      case OrderStatus.placed:
        return 'Placed';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.packed:
        return 'Packed';
      case OrderStatus.dispatched:
        return 'Dispatched';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get canCancel => this == OrderStatus.placed;

  bool get canEdit =>
      this == OrderStatus.placed || this == OrderStatus.confirmed;

  OrderStatus? get nextStatus {
    switch (this) {
      case OrderStatus.placed:
        return OrderStatus.confirmed;
      case OrderStatus.confirmed:
        return OrderStatus.packed;
      case OrderStatus.packed:
        return OrderStatus.dispatched;
      case OrderStatus.dispatched:
        return OrderStatus.delivered;
      default:
        return null;
    }
  }
}

class StatusChange {
  final OrderStatus status;
  final DateTime at;
  final String byUid;
  final String? note;

  const StatusChange({
    required this.status,
    required this.at,
    required this.byUid,
    this.note,
  });

  factory StatusChange.fromJson(Map<String, dynamic> json) {
    return StatusChange(
      status: OrderStatus.fromString(json['status'] as String),
      at: _parseDateTime(json['at']),
      byUid: json['byUid'] as String,
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status.name,
      'at': at.toIso8601String(),
      'byUid': byUid,
      if (note != null) 'note': note,
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'status': status.name,
      'at': Timestamp.fromDate(at),
      'byUid': byUid,
      if (note != null) 'note': note,
    };
  }
}

class OrderTotals {
  final double subtotal;
  final double roundOff;
  final double grandTotal;

  const OrderTotals({
    required this.subtotal,
    this.roundOff = 0,
    required this.grandTotal,
  });

  factory OrderTotals.fromJson(Map<String, dynamic> json) {
    return OrderTotals(
      subtotal: (json['subtotal'] as num?)?.toDouble() ??
          (json['taxable'] as num?)?.toDouble() ?? 0,
      roundOff: (json['roundOff'] as num?)?.toDouble() ?? 0,
      grandTotal: (json['grandTotal'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subtotal': subtotal,
      'roundOff': roundOff,
      'grandTotal': grandTotal,
    };
  }
}

class OrderItem {
  final String productId;
  final String variantId;
  final String name;
  final int cartons;
  final int packets;
  final int qty;
  final double unitPrice;
  final double lineTotal;
  final int shortQty;

  const OrderItem({
    required this.productId,
    required this.variantId,
    required this.name,
    required this.cartons,
    required this.packets,
    required this.qty,
    required this.unitPrice,
    required this.lineTotal,
    this.shortQty = 0,
  });

  String get qtyDisplay {
    if (cartons > 0 && packets > 0) return '$cartons box + $packets pkt ($qty)';
    if (cartons > 0) return '$cartons box ($qty)';
    return '$packets pkt';
  }

  OrderItem copyWith({
    String? productId,
    String? variantId,
    String? name,
    int? cartons,
    int? packets,
    int? qty,
    double? unitPrice,
    double? lineTotal,
    int? shortQty,
  }) {
    return OrderItem(
      productId: productId ?? this.productId,
      variantId: variantId ?? this.variantId,
      name: name ?? this.name,
      cartons: cartons ?? this.cartons,
      packets: packets ?? this.packets,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
      lineTotal: lineTotal ?? this.lineTotal,
      shortQty: shortQty ?? this.shortQty,
    );
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] as String,
      variantId: json['variantId'] as String,
      name: json['name'] as String,
      cartons: json['cartons'] as int,
      packets: json['packets'] as int,
      qty: json['qty'] as int,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      lineTotal: (json['lineTotal'] as num).toDouble(),
      shortQty: json['shortQty'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'variantId': variantId,
      'name': name,
      'cartons': cartons,
      'packets': packets,
      'qty': qty,
      'unitPrice': unitPrice,
      'lineTotal': lineTotal,
      'shortQty': shortQty,
    };
  }
}

class Order {
  final String id;
  final String orderNo;
  final String retailerId;
  final Map<String, dynamic> retailerSnapshot;
  final String bookedBy;
  final OrderStatus status;
  final List<StatusChange> statusHistory;
  final List<OrderItem> items;
  final OrderTotals totals;
  final String? cancelReason;
  final String? invoiceId;
  final String? assignedRepId;
  final String? assignedRepName;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Order({
    required this.id,
    required this.orderNo,
    required this.retailerId,
    required this.retailerSnapshot,
    required this.bookedBy,
    this.status = OrderStatus.placed,
    this.statusHistory = const [],
    this.items = const [],
    required this.totals,
    this.cancelReason,
    this.invoiceId,
    this.assignedRepId,
    this.assignedRepName,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get hasShortStock => items.any((item) => item.shortQty > 0);

  Order copyWith({
    String? id,
    String? orderNo,
    String? retailerId,
    Map<String, dynamic>? retailerSnapshot,
    String? bookedBy,
    OrderStatus? status,
    List<StatusChange>? statusHistory,
    List<OrderItem>? items,
    OrderTotals? totals,
    String? cancelReason,
    String? invoiceId,
    String? assignedRepId,
    String? assignedRepName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      orderNo: orderNo ?? this.orderNo,
      retailerId: retailerId ?? this.retailerId,
      retailerSnapshot: retailerSnapshot ?? this.retailerSnapshot,
      bookedBy: bookedBy ?? this.bookedBy,
      status: status ?? this.status,
      statusHistory: statusHistory ?? this.statusHistory,
      items: items ?? this.items,
      totals: totals ?? this.totals,
      cancelReason: cancelReason ?? this.cancelReason,
      invoiceId: invoiceId ?? this.invoiceId,
      assignedRepId: assignedRepId ?? this.assignedRepId,
      assignedRepName: assignedRepName ?? this.assignedRepName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      orderNo: json['orderNo'] as String,
      retailerId: json['retailerId'] as String,
      retailerSnapshot:
          Map<String, dynamic>.from(json['retailerSnapshot'] as Map),
      bookedBy: json['bookedBy'] as String,
      status: OrderStatus.fromString(json['status'] as String),
      statusHistory: (json['statusHistory'] as List<dynamic>?)
              ?.map((s) => StatusChange.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
      items: (json['items'] as List<dynamic>?)
              ?.map((i) => OrderItem.fromJson(i as Map<String, dynamic>))
              .toList() ??
          [],
      totals: OrderTotals.fromJson(json['totals'] as Map<String, dynamic>),
      cancelReason: json['cancelReason'] as String?,
      invoiceId: json['invoiceId'] as String?,
      assignedRepId: json['assignedRepId'] as String?,
      assignedRepName: json['assignedRepName'] as String?,
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderNo': orderNo,
      'retailerId': retailerId,
      'retailerSnapshot': retailerSnapshot,
      'bookedBy': bookedBy,
      'status': status.name,
      'statusHistory': statusHistory.map((s) => s.toJson()).toList(),
      'items': items.map((i) => i.toJson()).toList(),
      'totals': totals.toJson(),
      if (cancelReason != null) 'cancelReason': cancelReason,
      if (invoiceId != null) 'invoiceId': invoiceId,
      if (assignedRepId != null) 'assignedRepId': assignedRepId,
      if (assignedRepName != null) 'assignedRepName': assignedRepName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Order.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Order.fromJson({'id': doc.id, ...data});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson()..remove('id');
    json['createdAt'] = Timestamp.fromDate(createdAt);
    json['updatedAt'] = Timestamp.fromDate(updatedAt);
    json['statusHistory'] =
        statusHistory.map((s) => s.toFirestoreMap()).toList();
    return json;
  }
}

DateTime _parseDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.parse(value);
  return DateTime.now();
}
