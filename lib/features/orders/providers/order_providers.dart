import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

final retailerOrdersProvider = StreamProvider<List<QueryDocumentSnapshot>>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .asyncExpand((userDoc) {
    final retailerId = userDoc.data()?['retailerId'] as String?;
    if (retailerId == null) return Stream.value(<QueryDocumentSnapshot>[]);

    return FirebaseFirestore.instance
        .collection('orders')
        .where('retailerId', isEqualTo: retailerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs);
  });
});

final recentOrdersProvider =
    StreamProvider.family<List<QueryDocumentSnapshot>, int>((ref, limit) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .asyncExpand((userDoc) {
    final retailerId = userDoc.data()?['retailerId'] as String?;
    if (retailerId == null) return Stream.value(<QueryDocumentSnapshot>[]);

    return FirebaseFirestore.instance
        .collection('orders')
        .where('retailerId', isEqualTo: retailerId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs);
  });
});

final orderDetailProvider =
    StreamProvider.family<DocumentSnapshot, String>((ref, orderId) {
  return FirebaseFirestore.instance
      .collection('orders')
      .doc(orderId)
      .snapshots();
});
