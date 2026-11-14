import 'package:flutter/material.dart';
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
              'Price Breakup',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _Line(
              label: 'Taxable Value',
              value: GstCalculator.formatCurrency(totals.taxable),
            ),
            _Line(
              label: 'CGST',
              value: GstCalculator.formatCurrency(totals.cgst),
            ),
            _Line(
              label: 'SGST',
              value: GstCalculator.formatCurrency(totals.sgst),
            ),
            if (totals.roundOff != 0)
              _Line(
                label: 'Round Off',
                value: GstCalculator.formatCurrency(totals.roundOff),
              ),
            const Divider(height: 20),
            _Line(
              label: 'Grand Total',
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
