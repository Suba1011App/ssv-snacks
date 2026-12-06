import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../shared/utils/gst_calculator.dart';
import '../../../../shared/widgets/snow_form_view.dart';

class PriceHistoryFormView extends StatelessWidget {
  final String historyId;
  const PriceHistoryFormView({super.key, required this.historyId});

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ph =
        DemoData.priceHistory.where((p) => p.id == historyId).firstOrNull;

    if (ph == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text('Price history record not found',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('ID: $historyId',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      );
    }

    final productName = DemoData.products
            .where((p) => p.id == ph.productId)
            .firstOrNull
            ?.name ??
        ph.productId;

    final product =
        DemoData.products.where((p) => p.id == ph.productId).firstOrNull;
    final variantLabel = product?.variants
            .where((v) => v.variantId == ph.variantId)
            .firstOrNull
            ?.packLabel ??
        ph.variantId;

    final userName =
        DemoData.allUsers.where((u) => u.uid == ph.byUid).firstOrNull?.name ??
            ph.byUid;

    final change = ph.newPrice - ph.oldPrice;
    final isIncrease = change >= 0;

    return SnowFormView(
      title: 'Price Change — $productName',
      onBack: () => context.go('/portal/price-history'),
      sections: [
        SnowFormSection(
          title: 'Price Change Details',
          fields: [
            SnowFormField(
              label: 'Product',
              value: Text(productName,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            SnowFormField(
              label: 'Variant',
              value: Text(variantLabel),
            ),
            SnowFormField(
              label: 'Old Price',
              value: Text(GstCalculator.formatCurrency(ph.oldPrice)),
            ),
            SnowFormField(
              label: 'New Price',
              value: Text(GstCalculator.formatCurrency(ph.newPrice)),
            ),
            SnowFormField(
              label: 'Change',
              value: Text(
                '${isIncrease ? '+' : ''}${GstCalculator.formatCurrency(change)}',
                style: TextStyle(
                  color: isIncrease ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SnowFormField(
              label: 'Changed By',
              value: Text(userName),
            ),
            SnowFormField(
              label: 'Date',
              value: Text(_dateFmt.format(ph.at)),
            ),
          ],
        ),
      ],
    );
  }
}
