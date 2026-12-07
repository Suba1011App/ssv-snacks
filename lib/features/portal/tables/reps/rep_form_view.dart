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

class RepFormView extends ConsumerWidget {
  final String repId;
  const RepFormView({super.key, required this.repId});

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final rep = ref.watch(demoRepsProvider).where((r) => r.id == repId).firstOrNull;

    if (rep == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text('Rep not found', style: theme.textTheme.titleMedium),
          ],
        ),
      );
    }

    final retailers =
        ref.watch(demoRetailersProvider).where((r) => r.repId == repId).toList();
    final bookedOrders =
        ref.watch(demoOrdersProvider).where((o) => o.bookedBy == rep.uid).toList();

    return SnowFormView(
      title: rep.name,
      onBack: () => context.go('/portal/reps'),
      sections: [
        SnowFormSection(
          title: 'Rep Information',
          fields: [
            SnowFormField(
              label: 'Name',
              value: Text(rep.name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            SnowFormField(label: 'Phone', value: Text(rep.phone)),
            SnowFormField(label: 'UID', value: Text(rep.uid)),
            SnowFormField(
                label: 'Active', value: Text(rep.active ? 'Yes' : 'No')),
            SnowFormField(
              label: 'Created',
              value: Text(_dateFmt.format(rep.createdAt)),
            ),
          ],
        ),
      ],
      relatedLists: [
        SnowRelatedList<Retailer>(
          title: 'Assigned Retailers',
          columns: [
            SnowColumn(
              label: 'Shop Name',
              cellBuilder: (r) => Text(r.shopName,
                  style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w500)),
            ),
            SnowColumn(
              label: 'Owner',
              cellBuilder: (r) => Text(r.ownerName),
            ),
            SnowColumn(
              label: 'Area',
              cellBuilder: (r) => Text(r.area),
            ),
            SnowColumn(
              label: 'Status',
              cellBuilder: (r) {
                final (color, label) = switch (r.status) {
                  RetailerStatus.active => (Colors.green, 'Active'),
                  RetailerStatus.pending => (Colors.orange, 'Pending'),
                  RetailerStatus.inactive => (Colors.grey, 'Inactive'),
                };
                return Text(label,
                    style: TextStyle(
                        color: color, fontWeight: FontWeight.w600));
              },
            ),
          ],
          items: retailers,
          onRowTap: (r) => context.go('/portal/retailers/${r.id}'),
        ),
        SnowRelatedList<Order>(
          title: 'Booked Orders',
          columns: [
            SnowColumn(
              label: 'Order No',
              cellBuilder: (o) => Text(o.orderNo,
                  style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w500)),
            ),
            SnowColumn(
              label: 'Retailer',
              cellBuilder: (o) =>
                  Text(o.retailerSnapshot['shopName'] as String? ?? ''),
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
          ],
          items: bookedOrders,
          onRowTap: (o) => context.go('/portal/orders/${o.id}'),
        ),
      ],
    );
  }
}
