import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'features/auth/providers/auth_providers.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/signup_screen.dart';
import 'features/auth/screens/waiting_approval_screen.dart';
import 'shared/models/user_model.dart';
import 'core/demo/demo_app.dart';
import 'core/demo/demo_providers.dart';
import 'core/firebase/firestore_service.dart';
import 'core/theme/app_theme.dart';

final firestoreServiceProvider = Provider<FirestoreService>(
  (_) => FirestoreService(FirebaseFirestore.instance),
);

final appScreenProvider = StateProvider<AppScreen>((ref) => AppScreen.login);

enum AppScreen { login, register, app }

class SSVSnacksApp extends ConsumerWidget {
  const SSVSnacksApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'SSV Snacks',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends ConsumerWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(isFirebaseModeProvider.notifier).state = true;
    });

    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => const Scaffold(
        body: Center(child: Text('Something went wrong. Please restart.')),
      ),
      data: (user) {
        if (user == null) {
          return const _UnauthenticatedFlow();
        }
        return _AuthenticatedFlow(firebaseUser: user);
      },
    );
  }
}

class _UnauthenticatedFlow extends ConsumerStatefulWidget {
  const _UnauthenticatedFlow();

  @override
  ConsumerState<_UnauthenticatedFlow> createState() => _UnauthenticatedFlowState();
}

class _UnauthenticatedFlowState extends ConsumerState<_UnauthenticatedFlow> {
  bool _showRegister = false;

  @override
  Widget build(BuildContext context) {
    if (_showRegister) {
      return SignupScreen(
        onBack: () => setState(() => _showRegister = false),
      );
    }
    return LoginScreen(
      onRegister: () => setState(() => _showRegister = true),
    );
  }
}

class _AuthenticatedFlow extends ConsumerWidget {
  final User firebaseUser;
  const _AuthenticatedFlow({required this.firebaseUser});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Failed to load user data'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => ref.read(authServiceProvider).signOut(),
                child: const Text('Sign Out'),
              ),
            ],
          ),
        ),
      ),
      data: (appUser) {
        if (appUser == null) {
          return const WaitingApprovalScreen();
        }

        if (!appUser.active && appUser.role == UserRole.retailer) {
          return const WaitingApprovalScreen();
        }

        return DemoApp(
          firebaseUser: appUser,
          onSignOut: () => ref.read(authServiceProvider).signOut(),
        );
      },
    );
  }
}
