import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../../shared/models/order_model.dart';
import '../../shared/models/business_settings_model.dart';

class FirestoreService {
  final FirebaseFirestore _db;
  FirestoreService(this._db);

  // ── Place Order ──
  Future<String> placeOrder({
    required String retailerId,
    required Map<String, dynamic> retailerSnapshot,
    required String bookedBy,
    required List<OrderItem> items,
    required OrderTotals totals,
  }) async {
    final counterRef = _db.collection('counters').doc('orders');
    final orderNo = await _db.runTransaction<String>((tx) async {
      final snap = await tx.get(counterRef);
      final last = (snap.data()?['lastNumber'] as int?) ?? 0;
      final next = last + 1;
      tx.set(counterRef, {'lastNumber': next}, SetOptions(merge: true));
      return 'SO-${next.toString().padLeft(6, '0')}';
    });

    final now = DateTime.now();
    final order = Order(
      id: '',
      orderNo: orderNo,
      retailerId: retailerId,
      retailerSnapshot: retailerSnapshot,
      bookedBy: bookedBy,
      status: OrderStatus.placed,
      statusHistory: [
        StatusChange(status: OrderStatus.placed, at: now, byUid: bookedBy),
      ],
      items: items,
      totals: totals,
      createdAt: now,
      updatedAt: now,
    );

    final docRef = await _db.collection('orders').add(order.toFirestore());

    await _db.collection('notifications').add({
      'userId': 'owner',
      'title': 'New Order $orderNo',
      'body': '${retailerSnapshot['shopName']} placed a new order worth ₹${totals.grandTotal.toStringAsFixed(0)}',
      'type': 'newOrder',
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
      'metadata': {'orderId': docRef.id, 'orderNo': orderNo},
    });

    return docRef.id;
  }

  // ── Update Order Status ──
  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
    required String byUid,
    String? note,
  }) async {
    final now = DateTime.now();
    await _db.collection('orders').doc(orderId).update({
      'status': newStatus.name,
      'updatedAt': Timestamp.fromDate(now),
      'statusHistory': FieldValue.arrayUnion([
        {
          'status': newStatus.name,
          'at': Timestamp.fromDate(now),
          'byUid': byUid,
          if (note != null) 'note': note,
        }
      ]),
    });
  }

  // ── Approve Retailer ──
  Future<void> approveRetailer(String retailerId, String userId) async {
    final batch = _db.batch();
    batch.update(_db.collection('retailers').doc(retailerId), {
      'status': 'active',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.update(_db.collection('users').doc(userId), {
      'active': true,
    });
    await batch.commit();
  }

  // ── Reject Retailer ──
  Future<void> rejectRetailer(String retailerId, String userId) async {
    final batch = _db.batch();
    batch.update(_db.collection('retailers').doc(retailerId), {
      'status': 'inactive',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  // ── Update Settings ──
  Future<void> updateSettings(BusinessSettings settings) async {
    await _db
        .collection('settings')
        .doc('business')
        .set(settings.toFirestore(), SetOptions(merge: true));
  }

  // ── Update Stock ──
  Future<void> updateStock(String stockKey, {int? onHand, int? reserved, int? lowStockLevel}) async {
    final updates = <String, dynamic>{};
    if (onHand != null) updates['onHand'] = onHand;
    if (reserved != null) updates['reserved'] = reserved;
    if (lowStockLevel != null) updates['lowStockLevel'] = lowStockLevel;
    if (updates.isNotEmpty) {
      await _db.collection('stock').doc(stockKey).set(updates, SetOptions(merge: true));
    }
  }

  // ── Mark notification read ──
  Future<void> markNotificationRead(String notificationId) async {
    await _db.collection('notifications').doc(notificationId).update({'read': true});
  }

  // ── Mark all notifications read ──
  Future<void> markAllNotificationsRead(String userId) async {
    final snap = await _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('read', isEqualTo: false)
        .get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }

  // ── Assign Order to Sales Rep ──
  Future<void> assignOrder({
    required String orderId,
    required String orderNo,
    required String repId,
    required String repName,
  }) async {
    await _db.collection('orders').doc(orderId).update({
      'assignedRepId': repId,
      'assignedRepName': repName,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });

    await _db.collection('notifications').add({
      'userId': repId,
      'title': 'Order Assigned – $orderNo',
      'body': 'You have been assigned order $orderNo. Please review and follow up.',
      'type': 'orderStatus',
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
      'metadata': {'orderId': orderId, 'orderNo': orderNo},
    });
  }

  // ── Cancel Order ──
  Future<void> cancelOrder({
    required String orderId,
    required String byUid,
    required String reason,
  }) async {
    final now = DateTime.now();
    await _db.collection('orders').doc(orderId).update({
      'status': OrderStatus.cancelled.name,
      'cancelReason': reason,
      'updatedAt': Timestamp.fromDate(now),
      'statusHistory': FieldValue.arrayUnion([
        {
          'status': OrderStatus.cancelled.name,
          'at': Timestamp.fromDate(now),
          'byUid': byUid,
          'note': reason,
        }
      ]),
    });
  }

  // ── Add Product ──
  Future<String> addProduct(Map<String, dynamic> data) async {
    final ref = await _db.collection('products').add(data);
    return ref.id;
  }

  // ── Update Product ──
  Future<void> updateProduct(String productId, Map<String, dynamic> data) async {
    await _db.collection('products').doc(productId).update(data);
  }
}
