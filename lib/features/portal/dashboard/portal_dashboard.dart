import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/constants/app_labels.dart';
import '../../../shared/utils/gst_calculator.dart';
import '../../../shared/widgets/status_badge.dart';
import '../routing/portal_route_constants.dart';

class PortalDashboard extends ConsumerWidget {
  const PortalDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(demoOrdersProvider);
    final retailers = ref.watch(demoRetailersProvider);
    final theme = Theme.of(context);

    final totalRevenue = orders.fold<double>(
      0,
      (sum, o) => sum + o.totals.grandTotal,
    );
    final pendingCount = orders.where((o) => o.status.name == 'placed').length;
    final activeRetailers =
        retailers.where((r) => r.status.name == 'active').length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 600;
        final padding = isNarrow ? 16.0 : 24.0;

        return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Welcome to ${AppLabels.businessName} Admin Portal',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),

          // KPI tiles
          if (isNarrow)
            Column(
              children: [
                _KpiTile(label: 'Total Orders', value: '${orders.length}', icon: Icons.receipt_long_outlined, color: Colors.blue, onTap: () => context.go(PortalRoutes.orders)),
                const SizedBox(height: 12),
                _KpiTile(label: 'Total Revenue', value: GstCalculator.formatCurrencyWhole(totalRevenue.round()), icon: Icons.currency_rupee_outlined, color: Colors.green, onTap: () => context.go(PortalRoutes.orders)),
                const SizedBox(height: 12),
                _KpiTile(label: 'Pending Orders', value: '$pendingCount', icon: Icons.pending_actions_outlined, color: Colors.orange, onTap: () => context.go(PortalRoutes.orders)),
                const SizedBox(height: 12),
                _KpiTile(label: 'Active Retailers', value: '$activeRetailers', icon: Icons.store_outlined, color: Colors.purple, onTap: () => context.go(PortalRoutes.retailers)),
              ],
            )
          else
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _KpiTile(label: 'Total Orders', value: '${orders.length}', icon: Icons.receipt_long_outlined, color: Colors.blue, onTap: () => context.go(PortalRoutes.orders)),
                _KpiTile(label: 'Total Revenue', value: GstCalculator.formatCurrencyWhole(totalRevenue.round()), icon: Icons.currency_rupee_outlined, color: Colors.green, onTap: () => context.go(PortalRoutes.orders)),
                _KpiTile(label: 'Pending Orders', value: '$pendingCount', icon: Icons.pending_actions_outlined, color: Colors.orange, onTap: () => context.go(PortalRoutes.orders)),
                _KpiTile(label: 'Active Retailers', value: '$activeRetailers', icon: Icons.store_outlined, color: Colors.purple, onTap: () => context.go(PortalRoutes.retailers)),
              ],
            ),
          const SizedBox(height: 32),

          // Recent orders
          Text(
            'Recent Orders',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: DataTable(
              showCheckboxColumn: false,
              headingRowColor: WidgetStatePropertyAll(
                theme.colorScheme.surfaceContainerLow,
              ),
              columns: const [
                DataColumn(label: Text('Order No')),
                DataColumn(label: Text('Retailer')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Total'), numeric: true),
              ],
              rows: orders.take(5).map((order) {
                return DataRow(
                  onSelectChanged: (_) {
                    context.go('/portal/orders/${order.id}');
                  },
                  cells: [
                    DataCell(Text(
                      order.orderNo,
                      style: TextStyle(color: theme.colorScheme.primary),
                    )),
                    DataCell(Text(
                      order.retailerSnapshot['shopName'] as String? ?? '',
                    )),
                    DataCell(StatusBadge(status: order.status.name)),
                    DataCell(Text(
                      GstCalculator.formatCurrency(order.totals.grandTotal),
                    )),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
      },
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _KpiTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 180, maxWidth: 280),
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
