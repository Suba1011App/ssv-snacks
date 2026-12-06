import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../shared/models/stock_movement_model.dart';
import '../../../../shared/widgets/snow_form_view.dart';

class StockMovementFormView extends StatelessWidget {
  final String movementId;
  const StockMovementFormView({super.key, required this.movementId});

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final movement = DemoData.stockMovements.where((m) => m.id == movementId).firstOrNull;

    if (movement == null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
        const SizedBox(height: 12),
        Text('Movement not found', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text('ID: $movementId', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ]));
    }

    final user = DemoData.allUsers.where((u) => u.uid == movement.byUid).firstOrNull;

    final typeColor = switch (movement.type) {
      MovementType.stockIn => Colors.green,
      MovementType.reserve => Colors.blue,
      MovementType.release => Colors.teal,
      MovementType.dispatch => Colors.indigo,
      MovementType.adjust => Colors.orange,
    };

    return SnowFormView(
      title: 'Stock Movement: ${movement.id}',
      onBack: () => context.go('/portal/stock-movements'),
      sections: [
        SnowFormSection(title: 'Movement Details', fields: [
          SnowFormField(label: 'Stock Key', value: Text(movement.stockKey, style: TextStyle(fontWeight: FontWeight.w600, color: theme.colorScheme.primary))),
          SnowFormField(label: 'Type', value: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: typeColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6), border: Border.all(color: typeColor.withValues(alpha: 0.3))),
            child: Text(movement.type.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: typeColor)),
          )),
          SnowFormField(label: 'Quantity', value: Text('${movement.qty}', style: const TextStyle(fontWeight: FontWeight.w600))),
          SnowFormField(label: 'Reference Order', value: Text(movement.refOrderId ?? '-')),
          SnowFormField(label: 'Reason', value: Text(movement.reason)),
          SnowFormField(label: 'Changed By', value: Text(user?.name ?? movement.byUid)),
          SnowFormField(label: 'Date', value: Text(_dateFmt.format(movement.at))),
        ]),
      ],
    );
  }
}
