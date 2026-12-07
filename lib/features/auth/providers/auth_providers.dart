import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../shared/models/user_model.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (_) => FirebaseAuth.instance,
);

final firestoreProvider = Provider<FirebaseFirestore>(
  (_) => FirebaseFirestore.instance,
);

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final authState = ref.watch(authStateProvider);
  final user = authState.valueOrNull;
  if (user == null) return Stream.value(null);

  return ref
      .watch(firestoreProvider)
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((doc) {
    if (!doc.exists) return null;
    return AppUser.fromFirestore(doc);
  });
});

final userRoleProvider = Provider<UserRole?>((ref) {
  return ref.watch(currentUserProvider).valueOrNull?.role;
});

class AuthService {
  AuthService(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Future<User> signIn(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user!;
  }

  Future<User> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String shopName,
    required String address,
    required String area,
    required String pincode,
  }) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = result.user!;

    final retailerRef = _firestore.collection('retailers').doc();
    await retailerRef.set({
      'shopName': shopName,
      'ownerName': name,
      'phone': phone,
      'address': address,
      'area': area,
      'pincode': pincode,
      'state': 'Tamil Nadu',
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('users').doc(user.uid).set({
      'role': 'retailer',
      'name': name,
      'phone': phone,
      'pincode': pincode,
      'active': false,
      'retailerId': retailerRef.id,
    });

    await _firestore.collection('notifications').add({
      'userId': 'owner',
      'title': 'New Registration Request',
      'body': '$name ($shopName) has requested registration. Please review and approve.',
      'type': 'registrationRequest',
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
      'metadata': {
        'requesterId': user.uid,
        'shopName': shopName,
      },
    });

    return user;
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    ref.watch(firebaseAuthProvider),
    ref.watch(firestoreProvider),
  );
});
