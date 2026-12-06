import 'package:flutter/material.dart';
import '../../core/constants/app_labels.dart';
import '../utils/gst_calculator.dart';

class GstBreakupCard extends StatelessWidget {
  const GstBreakupCard({super.key, required this.totals});

  final OrderTotalsResult totals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLabels.orderTotal,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _Line(
              label: AppLabels.subtotal,
              value: GstCalculator.formatCurrency(totals.subtotal),
            ),
            if (totals.roundOff != 0)
              _Line(
                label: AppLabels.roundOff,
                value: GstCalculator.formatCurrency(totals.roundOff),
              ),
            const Divider(height: 20),
            _Line(
              label: AppLabels.grandTotal,
              value: GstCalculator.formatCurrencyWhole(totals.grandTotal),
              bold: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = bold
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.bodyMedium;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
