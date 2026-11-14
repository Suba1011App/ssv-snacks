import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum UserRole { owner, rep, retailer }

enum RetailerStatus { pending, active, inactive }

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (_) => FirebaseAuth.instance,
);

final firestoreProvider = Provider<FirebaseFirestore>(
  (_) => FirebaseFirestore.instance,
);

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

final userRoleProvider = FutureProvider<UserRole?>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return null;

  final idTokenResult = await user.getIdTokenResult(true);
  final role = idTokenResult.claims?['role'] as String?;
  return switch (role) {
    'owner' => UserRole.owner,
    'rep' => UserRole.rep,
    'retailer' => UserRole.retailer,
    _ => null,
  };
});

final retailerStatusProvider = FutureProvider<RetailerStatus?>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  final role = ref.watch(userRoleProvider).valueOrNull;
  if (user == null || role != UserRole.retailer) return null;

  final claims = (await user.getIdTokenResult()).claims;
  final retailerId = claims?['retailerId'] as String?;
  if (retailerId == null) return null;

  final doc = await ref
      .watch(firestoreProvider)
      .collection('retailers')
      .doc(retailerId)
      .get();
  if (!doc.exists) return null;

  final status = doc.data()?['status'] as String?;
  return switch (status) {
    'pending' => RetailerStatus.pending,
    'active' => RetailerStatus.active,
    'inactive' => RetailerStatus.inactive,
    _ => null,
  };
});

class AuthService {
  AuthService(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String? _verificationId;

  Future<void> sendOtp(String phoneNumber) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (e) {
        throw e;
      },
      codeSent: (verificationId, _) {
        _verificationId = verificationId;
      },
      codeAutoRetrievalTimeout: (verificationId) {
        _verificationId = verificationId;
      },
      timeout: const Duration(seconds: 60),
    );
  }

  Future<UserCredential> verifyOtp(String smsCode) async {
    if (_verificationId == null) {
      throw StateError('Call sendOtp first');
    }
    final credential = PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: smsCode,
    );
    return _auth.signInWithCredential(credential);
  }

  Future<void> registerRetailer({
    required String shopName,
    required String ownerName,
    required String address,
    required String area,
    required String state,
    String? gstin,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Not signed in');

    final retailerRef = _firestore.collection('retailers').doc();
    await retailerRef.set({
      'shopName': shopName,
      'ownerName': ownerName,
      'phone': user.phoneNumber,
      'gstin': gstin,
      'address': address,
      'area': area,
      'state': state,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('users').doc(user.uid).set({
      'role': 'retailer',
      'name': ownerName,
      'phone': user.phoneNumber,
      'active': true,
      'retailerId': retailerRef.id,
    });
  }

  Future<void> signOut() => _auth.signOut();
}

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    ref.watch(firebaseAuthProvider),
    ref.watch(firestoreProvider),
  );
});
