import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../shared/utils/gst_calculator.dart';
import '../../../../shared/widgets/snow_form_view.dart';

class InvoiceFormView extends StatelessWidget {
  final String invoiceId;
  const InvoiceFormView({super.key, required this.invoiceId});

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final invoice =
        DemoData.invoices.where((i) => i.id == invoiceId).firstOrNull;

    if (invoice == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text('Invoice not found', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('ID: $invoiceId',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      );
    }

    return SnowFormView(
      title: 'Invoice ${invoice.invoiceNo}',
      onBack: () => context.go('/portal/invoices'),
      sections: [
        SnowFormSection(
          title: 'Invoice Information',
          fields: [
            SnowFormField(
              label: 'Invoice Number',
              value: Text(invoice.invoiceNo,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  )),
            ),
            SnowFormField(
              label: 'Financial Year',
              value: Text(invoice.financialYear),
            ),
            SnowFormField(
              label: 'Issued At',
              value: Text(_dateFmt.format(invoice.issuedAt)),
            ),
            SnowFormField(
              label: 'PDF URL',
              value:
                  Text(invoice.pdfUrl.isNotEmpty ? invoice.pdfUrl : '-'),
            ),
          ],
        ),
        SnowFormSection(
          title: 'Linked Order',
          fields: [
            SnowFormField(
              label: 'Order ID',
              value: Text(
                invoice.orderId,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        SnowFormSection(
          title: 'Totals',
          fields: [
            SnowFormField(
              label: 'Subtotal',
              value: Text(
                  GstCalculator.formatCurrency(invoice.totals.subtotal)),
            ),
            SnowFormField(
              label: 'Round Off',
              value: Text(
                  GstCalculator.formatCurrency(invoice.totals.roundOff)),
            ),
            SnowFormField(
              label: 'Grand Total',
              value: Text(
                GstCalculator.formatCurrency(invoice.totals.grandTotal),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
