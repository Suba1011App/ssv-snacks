import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/auth_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Not signed in'));
          }
          return _ProfileBody(
            userId: user.retailerId ?? user.uid,
            role: user.role.name,
          );
        },
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  final String userId;
  final String role;

  const _ProfileBody({required this.userId, required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    if (role != 'retailer') {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InfoTile(label: 'Role', value: role.toUpperCase()),
          const SizedBox(height: 32),
          _SignOutButton(ref: ref),
        ],
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('retailers')
          .doc(userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text('Shop not found'));
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.store, color: theme.colorScheme.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            data['shopName'] ?? '',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _InfoTile(label: 'Owner', value: data['ownerName'] ?? ''),
                    _InfoTile(label: 'Phone', value: data['phone'] ?? ''),
                    _InfoTile(label: 'Address', value: data['address'] ?? ''),
                    _InfoTile(label: 'Area', value: data['area'] ?? ''),
                    _InfoTile(label: 'State', value: data['state'] ?? ''),
                    if (data['gstin'] != null)
                      _InfoTile(label: 'GSTIN', value: data['gstin']),
                    if (data['repId'] != null)
                      _RepInfo(repId: data['repId']),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _showEditDialog(context, data),
              icon: const Icon(Icons.edit),
              label: const Text('Request Changes'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Edits will be sent to the owner for approval.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _SignOutButton(ref: ref),
          ],
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, Map<String, dynamic> data) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Edit request feature — contact the owner to update details'),
      ),
    );
  }
}

class _RepInfo extends StatelessWidget {
  final String repId;

  const _RepInfo({required this.repId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('reps').doc(repId).get(),
      builder: (context, snap) {
        final name = snap.data?.get('name') ?? 'Assigned';
        return _InfoTile(label: 'Sales Rep', value: name.toString());
      },
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _SignOutButton extends StatelessWidget {
  final WidgetRef ref;

  const _SignOutButton({required this.ref});

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: () {
        ref.read(authNotifierProvider.notifier).signOut();
      },
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
      ),
      child: const Text('Sign Out'),
    );
  }
}
