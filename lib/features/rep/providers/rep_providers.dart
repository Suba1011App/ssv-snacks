import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

final repIdProvider = FutureProvider<String?>((ref) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return null;
  final doc = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .get();
  return doc.data()?['repId'] as String?;
});

final assignedRetailersProvider =
    StreamProvider<List<QueryDocumentSnapshot>>((ref) {
  final repIdAsync = ref.watch(repIdProvider);
  final repId = repIdAsync.valueOrNull;
  if (repId == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('retailers')
      .where('repId', isEqualTo: repId)
      .where('status', isEqualTo: 'active')
      .snapshots()
      .map((snap) => snap.docs);
});

final repTodayOrdersProvider =
    StreamProvider<List<QueryDocumentSnapshot>>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return Stream.value([]);

  final today = DateTime.now();
  final startOfDay = DateTime(today.year, today.month, today.day);

  return FirebaseFirestore.instance
      .collection('orders')
      .where('bookedBy', isEqualTo: uid)
      .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs);
});

final retailerSearchProvider = StateProvider<String>((ref) => '');

final filteredRetailersProvider =
    Provider<AsyncValue<List<QueryDocumentSnapshot>>>((ref) {
  final retailers = ref.watch(assignedRetailersProvider);
  final search = ref.watch(retailerSearchProvider).toLowerCase().trim();

  return retailers.whenData((list) {
    if (search.isEmpty) return list;
    return list.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final shopName = (data['shopName'] ?? '').toString().toLowerCase();
      final ownerName = (data['ownerName'] ?? '').toString().toLowerCase();
      return shopName.contains(search) || ownerName.contains(search);
    }).toList();
  });
});
