import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../shared/models/user_model.dart';

enum AuthResult { existingUser, newUser }

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (_) => FirebaseAuth.instance,
);

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

final currentUserProvider = FutureProvider<AppUser?>((ref) async {
  final authState = ref.watch(authStateProvider);
  final user = authState.valueOrNull;
  if (user == null) return null;

  final doc = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .get();

  if (!doc.exists) return null;
  return AppUser.fromFirestore(doc);
});

final userRoleProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider);
  return user.valueOrNull?.role.name;
});

final retailerStatusProvider = FutureProvider<String?>((ref) async {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null || user.role != UserRole.retailer || user.retailerId == null) {
    return null;
  }

  final doc = await FirebaseFirestore.instance
      .collection('retailers')
      .doc(user.retailerId)
      .get();

  return doc.data()?['status'] as String?;
});

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(firebaseAuthProvider));
});

class AuthState {
  final String? verificationId;
  final bool codeSent;
  final bool verifying;

  const AuthState({
    this.verificationId,
    this.codeSent = false,
    this.verifying = false,
  });

  AuthState copyWith({
    String? verificationId,
    bool? codeSent,
    bool? verifying,
  }) {
    return AuthState(
      verificationId: verificationId ?? this.verificationId,
      codeSent: codeSent ?? this.codeSent,
      verifying: verifying ?? this.verifying,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final FirebaseAuth _auth;

  AuthNotifier(this._auth) : super(const AuthState());

  Future<void> verifyPhone(String phoneNumber) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (e) {
        throw e;
      },
      codeSent: (verificationId, resendToken) {
        state = state.copyWith(
          verificationId: verificationId,
          codeSent: true,
        );
      },
      codeAutoRetrievalTimeout: (verificationId) {
        state = state.copyWith(verificationId: verificationId);
      },
    );
  }

  Future<AuthResult> confirmOtp(String otp) async {
    final verificationId = state.verificationId;
    if (verificationId == null) throw Exception('No verification in progress');

    state = state.copyWith(verifying: true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );
      final result = await _auth.signInWithCredential(credential);

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(result.user!.uid)
          .get();

      if (!userDoc.exists) {
        return AuthResult.newUser;
      }
      return AuthResult.existingUser;
    } finally {
      state = state.copyWith(verifying: false);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    state = const AuthState();
  }
}
