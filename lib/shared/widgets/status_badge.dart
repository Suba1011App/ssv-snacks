import 'package:flutter/material.dart';
import '../../core/constants/app_labels.dart';
import '../../core/theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.statusColor(status);
    final label =
        AppLabels.orderStatusLabels[status] ?? status.toUpperCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _statusIcon(status),
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  static IconData _statusIcon(String status) => switch (status) {
    'placed' => Icons.receipt_long,
    'confirmed' => Icons.check_circle_outline,
    'packed' => Icons.inventory_2,
    'dispatched' => Icons.local_shipping,
    'delivered' => Icons.done_all,
    'cancelled' => Icons.cancel,
    _ => Icons.circle,
  };
}
