import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../../shared/models/product_model.dart';
import '../../shared/models/category_model.dart';
import '../../shared/models/order_model.dart';
import '../../shared/models/retailer_model.dart';
import '../../shared/models/stock_model.dart';
import '../../shared/models/business_settings_model.dart';
import '../../shared/models/notification_model.dart';
import '../../shared/models/rep_model.dart';

final _db = FirebaseFirestore.instance;

// ── Products (live stream) ──
final firestoreProductsProvider = StreamProvider<List<Product>>((ref) {
  return _db
      .collection('products')
      .orderBy('name')
      .snapshots()
      .map((snap) => snap.docs.map((d) => Product.fromFirestore(d)).toList());
});

// ── Categories (live stream) ──
final firestoreCategoriesProvider = StreamProvider<List<Category>>((ref) {
  return _db
      .collection('categories')
      .orderBy('sortOrder')
      .snapshots()
      .map((snap) => snap.docs.map((d) => Category.fromFirestore(d)).toList());
});

// ── Stock (live stream) ──
final firestoreStockProvider = StreamProvider<List<Stock>>((ref) {
  return _db
      .collection('stock')
      .snapshots()
      .map((snap) => snap.docs.map((d) => Stock.fromFirestore(d)).toList());
});

// ── All Orders (live stream, for owner) ──
final firestoreOrdersProvider = StreamProvider<List<Order>>((ref) {
  return _db
      .collection('orders')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Order.fromFirestore(d)).toList());
});

// ── Retailer's Orders ──
final firestoreRetailerOrdersProvider =
    StreamProvider.family<List<Order>, String>((ref, retailerId) {
  return _db
      .collection('orders')
      .where('retailerId', isEqualTo: retailerId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Order.fromFirestore(d)).toList());
});

// ── All Retailers (live stream) ──
final firestoreRetailersProvider = StreamProvider<List<Retailer>>((ref) {
  return _db
      .collection('retailers')
      .orderBy('shopName')
      .snapshots()
      .map((snap) => snap.docs.map((d) => Retailer.fromFirestore(d)).toList());
});

// ── Business Settings (single doc) ──
final firestoreSettingsProvider = StreamProvider<BusinessSettings>((ref) {
  return _db.collection('settings').doc('business').snapshots().map((doc) {
    if (!doc.exists) return const BusinessSettings(legalName: 'SSV Snacks', address: '', state: 'Tamil Nadu');
    return BusinessSettings.fromFirestore(doc);
  });
});

// ── Notifications for a user ──
final firestoreNotificationsProvider =
    StreamProvider.family<List<AppNotification>, String>((ref, userId) {
  return _db
      .collection('notifications')
      .where('userId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((snap) => snap.docs.map((d) => AppNotification.fromFirestore(d)).toList());
});

// ── Unread count for a user ──
final firestoreUnreadCountProvider =
    StreamProvider.family<int, String>((ref, userId) {
  return _db
      .collection('notifications')
      .where('userId', isEqualTo: userId)
      .where('read', isEqualTo: false)
      .snapshots()
      .map((snap) => snap.docs.length);
});

// ── All Reps (live stream) ──
final firestoreRepsProvider = StreamProvider<List<Rep>>((ref) {
  return _db
      .collection('reps')
      .orderBy('name')
      .snapshots()
      .map((snap) => snap.docs.map((d) => Rep.fromFirestore(d)).toList());
});

// ── Order counter (for generating order numbers) ──
final firestoreOrderCounterProvider = StreamProvider<int>((ref) {
  return _db
      .collection('counters')
      .doc('orders')
      .snapshots()
      .map((doc) => (doc.data()?['lastNumber'] as int?) ?? 0);
});
