import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../shared/utils/gst_calculator.dart';
import '../../../shared/models/order_model.dart';

class ReportsView extends ConsumerWidget {
  const ReportsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final orders = ref.watch(demoOrdersProvider);
    final stock = ref.watch(demoStockProvider);
    final retailers = ref.watch(demoRetailersProvider);

    final totalRevenue =
        orders.fold<double>(0, (sum, o) => sum + o.totals.grandTotal);
    final avgOrderValue =
        orders.isEmpty ? 0.0 : totalRevenue / orders.length;

    final statusCounts = <OrderStatus, int>{};
    for (final o in orders) {
      statusCounts[o.status] = (statusCounts[o.status] ?? 0) + 1;
    }

    final inStockCount = stock.where((s) => s.isInStock).length;
    final lowStockCount = stock.where((s) => s.isLowStock).length;
    final outOfStockCount = stock.where((s) => s.isOutOfStock).length;

    final activeRetailers =
        retailers.where((r) => r.status.name == 'active').length;
    final pendingRetailers =
        retailers.where((r) => r.status.name == 'pending').length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Reports',
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('Business analytics and summaries',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 24),

          _ReportCard(
            title: 'Sales Summary',
            icon: Icons.analytics_outlined,
            color: Colors.blue,
            children: [
              _ReportRow(
                  label: 'Total Orders', value: '${orders.length}'),
              _ReportRow(
                  label: 'Total Revenue',
                  value: GstCalculator.formatCurrency(totalRevenue)),
              _ReportRow(
                  label: 'Avg Order Value',
                  value: GstCalculator.formatCurrency(avgOrderValue)),
              const Divider(height: 24),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('Orders by Status',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    )),
              ),
              ...OrderStatus.values.map((status) {
                final count = statusCounts[status] ?? 0;
                if (count == 0) return const SizedBox.shrink();
                return _ReportRow(
                  label: status.label,
                  value: '$count',
                );
              }),
            ],
          ),
          const SizedBox(height: 16),

          _ReportCard(
            title: 'Inventory Summary',
            icon: Icons.inventory_2_outlined,
            color: Colors.orange,
            children: [
              _ReportRow(
                  label: 'Total SKUs', value: '${stock.length}'),
              _ReportRow(
                label: 'In Stock',
                value: '$inStockCount',
                valueColor: Colors.green,
              ),
              _ReportRow(
                label: 'Low Stock',
                value: '$lowStockCount',
                valueColor: Colors.orange,
              ),
              _ReportRow(
                label: 'Out of Stock',
                value: '$outOfStockCount',
                valueColor: Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 16),

          _ReportCard(
            title: 'People Summary',
            icon: Icons.people_outlined,
            color: Colors.purple,
            children: [
              _ReportRow(
                  label: 'Total Retailers',
                  value: '${retailers.length}'),
              _ReportRow(
                  label: 'Active Retailers', value: '$activeRetailers'),
              _ReportRow(
                  label: 'Pending Retailers',
                  value: '$pendingRetailers'),
              _ReportRow(
                  label: 'Total Reps',
                  value: '${ref.watch(demoRepsProvider).length}'),
              _ReportRow(
                  label: 'Total Users',
                  value: '${ref.watch(demoAllUsersProvider).length}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<Widget> children;

  const _ReportCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Text(title,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _ReportRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              )),
          Text(value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: valueColor,
              )),
        ],
      ),
    );
  }
}
