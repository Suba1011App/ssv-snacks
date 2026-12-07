import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/stock_model.dart';
import '../../../../shared/models/stock_movement_model.dart';
import '../../../../shared/widgets/snow_form_view.dart';
import '../../../../shared/widgets/snow_related_list.dart';
import '../../../../shared/widgets/snow_table_view.dart';

class StockFormView extends ConsumerWidget {
  final String stockKey;
  const StockFormView({super.key, required this.stockKey});

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final stock = ref.watch(demoStockProvider).where((s) => s.stockKey == stockKey).firstOrNull;

    if (stock == null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
        const SizedBox(height: 12),
        Text('Stock record not found', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text('Key: $stockKey', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ]));
    }

    final movements = DemoData.stockMovements.where((m) => m.stockKey == stockKey).toList();

    final String statusLabel;
    final Color statusColor;
    if (stock.isOutOfStock) { statusLabel = 'Out of Stock'; statusColor = Colors.red; }
    else if (stock.isLowStock) { statusLabel = 'Low Stock'; statusColor = Colors.orange; }
    else { statusLabel = 'In Stock'; statusColor = Colors.green; }

    return SnowFormView(
      title: 'Stock: $stockKey',
      onBack: () => context.go('/portal/stock'),
      sections: [
        SnowFormSection(title: 'Stock Information', fields: [
          SnowFormField(label: 'Stock Key', value: Text(stock.stockKey, style: TextStyle(fontWeight: FontWeight.w600, color: theme.colorScheme.primary))),
          SnowFormField(label: 'On Hand', value: Text('${stock.onHand}')),
          SnowFormField(label: 'Reserved', value: Text('${stock.reserved}')),
          SnowFormField(label: 'Available', value: Text('${stock.available}', style: const TextStyle(fontWeight: FontWeight.w600))),
          SnowFormField(label: 'Low Stock Level', value: Text('${stock.lowStockLevel}')),
          SnowFormField(label: 'Status', value: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6), border: Border.all(color: statusColor.withValues(alpha: 0.3))),
            child: Text(statusLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: statusColor)),
          )),
        ]),
      ],
      relatedLists: [
        SnowRelatedList<StockMovement>(
          title: 'Stock Movements',
          columns: [
            SnowColumn(label: 'Type', cellBuilder: (m) => _typeBadge(m.type)),
            SnowColumn(label: 'Qty', numeric: true, cellBuilder: (m) => Text('${m.qty}')),
            SnowColumn(label: 'Reason', cellBuilder: (m) => Text(m.reason)),
            SnowColumn(label: 'By', cellBuilder: (m) {
              final user = ref.watch(demoAllUsersProvider).where((u) => u.uid == m.byUid).firstOrNull;
              return Text(user?.name ?? m.byUid);
            }),
            SnowColumn(label: 'Date', cellBuilder: (m) => Text(_dateFmt.format(m.at))),
          ],
          items: movements,
        ),
      ],
    );
  }
}

Widget _typeBadge(MovementType type) {
  final color = switch (type) {
    MovementType.stockIn => Colors.green,
    MovementType.reserve => Colors.blue,
    MovementType.release => Colors.teal,
    MovementType.dispatch => Colors.indigo,
    MovementType.adjust => Colors.orange,
  };
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
    child: Text(type.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
  );
}
