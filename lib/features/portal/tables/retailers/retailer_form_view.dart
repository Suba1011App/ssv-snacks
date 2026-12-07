import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/order_model.dart';
import '../../../../shared/models/retailer_model.dart';
import '../../../../shared/utils/gst_calculator.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../../shared/widgets/snow_form_view.dart';
import '../../../../shared/widgets/snow_related_list.dart';
import '../../../../shared/widgets/snow_table_view.dart';

class RetailerFormView extends ConsumerWidget {
  final String retailerId;
  const RetailerFormView({super.key, required this.retailerId});

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final retailer =
        ref.watch(demoRetailersProvider).where((r) => r.id == retailerId).firstOrNull;

    if (retailer == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text('Retailer not found', style: theme.textTheme.titleMedium),
          ],
        ),
      );
    }

    final repName = ref.watch(demoRepsProvider)
            .where((r) => r.id == retailer.repId)
            .firstOrNull
            ?.name ??
        retailer.repId;

    final orders =
        ref.watch(demoOrdersProvider).where((o) => o.retailerId == retailerId).toList();

    final (statusColor, statusLabel) = switch (retailer.status) {
      RetailerStatus.active => (Colors.green, 'Active'),
      RetailerStatus.pending => (Colors.orange, 'Pending'),
      RetailerStatus.inactive => (Colors.grey, 'Inactive'),
    };

    return SnowFormView(
      title: retailer.shopName,
      onBack: () => context.go('/portal/retailers'),
      sections: [
        SnowFormSection(
          title: 'Shop Information',
          fields: [
            SnowFormField(
              label: 'Shop Name',
              value: Text(retailer.shopName,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            SnowFormField(
              label: 'Owner Name',
              value: Text(retailer.ownerName),
            ),
            SnowFormField(
              label: 'Phone',
              value: Text(retailer.phone),
            ),
            SnowFormField(
              label: 'GSTIN',
              value: Text(retailer.gstin ?? '-'),
            ),
          ],
        ),
        SnowFormSection(
          title: 'Location',
          fields: [
            SnowFormField(label: 'Address', value: Text(retailer.address)),
            SnowFormField(label: 'Area', value: Text(retailer.area)),
            SnowFormField(label: 'State', value: Text(retailer.state)),
          ],
        ),
        SnowFormSection(
          title: 'Account',
          fields: [
            SnowFormField(
              label: 'Status',
              value: Text(statusLabel,
                  style: TextStyle(
                      color: statusColor, fontWeight: FontWeight.w600)),
            ),
            SnowFormField(
              label: 'Assigned Rep',
              value: Text(repName),
            ),
            SnowFormField(
              label: 'Created',
              value: Text(_dateFmt.format(retailer.createdAt)),
            ),
            SnowFormField(
              label: 'Updated',
              value: Text(_dateFmt.format(retailer.updatedAt)),
            ),
          ],
        ),
      ],
      relatedLists: [
        SnowRelatedList<Order>(
          title: 'Orders',
          columns: [
            SnowColumn(
              label: 'Order No',
              cellBuilder: (o) => Text(o.orderNo,
                  style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w500)),
            ),
            SnowColumn(
              label: 'Status',
              cellBuilder: (o) => StatusBadge(status: o.status.name),
            ),
            SnowColumn(
              label: 'Total',
              numeric: true,
              cellBuilder: (o) =>
                  Text(GstCalculator.formatCurrency(o.totals.grandTotal)),
            ),
            SnowColumn(
              label: 'Created',
              cellBuilder: (o) => Text(_dateFmt.format(o.createdAt)),
            ),
          ],
          items: orders,
          onRowTap: (o) => context.go('/portal/orders/${o.id}'),
        ),
      ],
    );
  }
}
