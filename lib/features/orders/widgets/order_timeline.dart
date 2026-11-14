import 'package:flutter/material.dart';

class OrderTimeline extends StatelessWidget {
  final String currentStatus;
  final List<Map<String, dynamic>> statusHistory;

  const OrderTimeline({
    super.key,
    required this.currentStatus,
    required this.statusHistory,
  });

  static const _steps = ['placed', 'confirmed', 'packed', 'dispatched', 'delivered'];
  static const _labels = {
    'placed': 'Placed',
    'confirmed': 'Confirmed',
    'packed': 'Packed',
    'dispatched': 'Dispatched',
    'delivered': 'Delivered',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCancelled = currentStatus == 'cancelled';
    final currentIndex = _steps.indexOf(currentStatus);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isCancelled)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.cancel, color: theme.colorScheme.error),
                const SizedBox(width: 8),
                Text('Order Cancelled',
                    style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onErrorContainer)),
              ],
            ),
          ),
        ...List.generate(_steps.length, (i) {
          final step = _steps[i];
          final historyEntry = statusHistory.where(
            (h) => h['status'] == step,
          );
          final isCompleted = !isCancelled && i <= currentIndex;
          final isCurrent = !isCancelled && i == currentIndex;

          String? dateStr;
          if (historyEntry.isNotEmpty) {
            final at = historyEntry.first['at'];
            if (at != null) {
              try {
                final dt = (at as dynamic).toDate() as DateTime;
                dateStr =
                    '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
              } catch (_) {}
            }
          }

          return _TimelineStep(
            label: _labels[step] ?? step,
            dateStr: dateStr,
            isCompleted: isCompleted,
            isCurrent: isCurrent,
            isLast: i == _steps.length - 1,
            isCancelled: isCancelled,
          );
        }),
      ],
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final String label;
  final String? dateStr;
  final bool isCompleted;
  final bool isCurrent;
  final bool isLast;
  final bool isCancelled;

  const _TimelineStep({
    required this.label,
    this.dateStr,
    required this.isCompleted,
    required this.isCurrent,
    required this.isLast,
    required this.isCancelled,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isCancelled
        ? theme.colorScheme.outlineVariant
        : isCompleted
            ? theme.colorScheme.primary
            : theme.colorScheme.outlineVariant;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted ? color : Colors.transparent,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: color,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                      color: isCompleted
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (dateStr != null)
                    Text(
                      dateStr!,
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
