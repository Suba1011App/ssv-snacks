import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../shared/utils/gst_calculator.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        leading: _menuButton(context),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome back',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            _CounterTiles(),
            const SizedBox(height: 24),
            Text('Needs Attention',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _AttentionCard(
              icon: Icons.hourglass_top,
              label: 'Orders to confirm',
              route: AppRoutes.adminOrders,
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .where('status', isEqualTo: 'placed')
                  .snapshots(),
            ),
            _AttentionCard(
              icon: Icons.person_add,
              label: 'Retailer sign-ups',
              route: AppRoutes.adminRetailers,
              stream: FirebaseFirestore.instance
                  .collection('retailers')
                  .where('status', isEqualTo: 'pending')
                  .snapshots(),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _menuButton(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= 800) return null;
    return IconButton(
      icon: const Icon(Icons.menu),
      onPressed: () => Scaffold.of(context).openDrawer(),
    );
  }
}

class _CounterTiles extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _Tile(icon: Icons.receipt_long, label: "Today's Orders", value: '—'),
        _Tile(icon: Icons.currency_rupee, label: "Today's Value", value: '—'),
        _Tile(icon: Icons.warning_amber, label: 'Low Stock', value: '—'),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 180,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(value,
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({
    required this.icon,
    required this.label,
    required this.route,
    required this.stream,
  });

  final IconData icon;
  final String label;
  final String route;
  final Stream<QuerySnapshot> stream;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snap) {
        final count = snap.data?.docs.length ?? 0;
        if (count == 0) return const SizedBox.shrink();

        return Card(
          child: ListTile(
            leading: Icon(icon, color: theme.colorScheme.error),
            title: Text('$count $label'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(route),
          ),
        );
      },
    );
  }
}
