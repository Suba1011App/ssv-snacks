import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/status_badge.dart';
import '../providers/rep_providers.dart';

class RepHomeScreen extends ConsumerWidget {
  const RepHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final todayOrders = ref.watch(repTodayOrdersProvider);
    final retailers = ref.watch(assignedRetailersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Rep'),
        actions: [
          _ConnectivityPill(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _StatCard(
                label: 'Today\'s Orders',
                value: todayOrders.valueOrNull?.length.toString() ?? '...',
                icon: Icons.receipt,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'My Retailers',
                value: retailers.valueOrNull?.length.toString() ?? '...',
                icon: Icons.store,
                color: theme.colorScheme.tertiary,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Today\'s Orders',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          todayOrders.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
            data: (orders) {
              if (orders.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text('No orders booked today',
                          style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                    ),
                  ),
                );
              }
              return Column(
                children: orders.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final retailerSnap =
                      data['retailerSnapshot'] as Map<String, dynamic>? ?? {};
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(
                        retailerSnap['shopName']?.toString() ?? 'Unknown Shop',
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        '${data['orderNo'] ?? 'Waiting to sync'} · '
                        '₹${(data['totals']?['grandTotal'] ?? 0).toStringAsFixed(0)}',
                      ),
                      trailing: StatusBadge(status: data['status'] ?? ''),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              Text(value,
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              Text(label,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConnectivityPill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Simplified — in production, use connectivity_plus package
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Chip(
        avatar: const Icon(Icons.wifi, size: 16),
        label: const Text('Online'),
        backgroundColor: Colors.green.withValues(alpha: 0.15),
        side: BorderSide.none,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
