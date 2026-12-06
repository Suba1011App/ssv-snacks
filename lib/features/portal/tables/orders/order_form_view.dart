import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../shared/models/order_model.dart';
import '../../../../shared/utils/gst_calculator.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../../shared/widgets/snow_form_view.dart';
import '../../../../shared/widgets/snow_related_list.dart';
import '../../../../shared/widgets/snow_table_view.dart';

class OrderFormView extends StatelessWidget {
  final String orderId;
  const OrderFormView({super.key, required this.orderId});

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final order = DemoData.orders.where((o) => o.id == orderId).firstOrNull;

    if (order == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text('Order not found',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('ID: $orderId',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                )),
          ],
        ),
      );
    }

    final bookedByUser = DemoData.allUsers
        .where((u) => u.uid == order.bookedBy)
        .firstOrNull;

    return SnowFormView(
      title: 'Order ${order.orderNo}',
      titleTrailing: StatusBadge(status: order.status.name),
      onBack: () => context.go('/portal/orders'),
      actions: _buildActions(context, order),
      sections: [
        SnowFormSection(
          title: 'Order Information',
          fields: [
            SnowFormField(
              label: 'Order Number',
              value: Text(order.orderNo,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  )),
            ),
            SnowFormField(
              label: 'Status',
              value: StatusBadge(status: order.status.name),
            ),
            SnowFormField(
              label: 'Booked By',
              value: Text(bookedByUser?.name ?? order.bookedBy),
            ),
            SnowFormField(
              label: 'Items Count',
              value: Text('${order.items.length} line items'),
            ),
            SnowFormField(
              label: 'Created',
              value: Text(_dateFmt.format(order.createdAt)),
            ),
            SnowFormField(
              label: 'Updated',
              value: Text(_dateFmt.format(order.updatedAt)),
            ),
            if (order.cancelReason != null)
              SnowFormField(
                label: 'Cancel Reason',
                value: Text(
                  order.cancelReason!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            if (order.invoiceId != null)
              SnowFormField(
                label: 'Invoice ID',
                value: Text(order.invoiceId!),
              ),
          ],
        ),
        SnowFormSection(
          title: 'Retailer Details',
          fields: [
            SnowFormField(
              label: 'Shop Name',
              value: Text(
                order.retailerSnapshot['shopName'] as String? ?? '-',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            SnowFormField(
              label: 'Owner Name',
              value: Text(
                  order.retailerSnapshot['ownerName'] as String? ?? '-'),
            ),
            SnowFormField(
              label: 'Phone',
              value: Text(
                  order.retailerSnapshot['phone'] as String? ?? '-'),
            ),
            SnowFormField(
              label: 'Address',
              value: Text(
                  order.retailerSnapshot['address'] as String? ?? '-'),
            ),
          ],
        ),
        SnowFormSection(
          title: 'Order Totals',
          fields: [
            SnowFormField(
              label: 'Subtotal',
              value: Text(
                  GstCalculator.formatCurrency(order.totals.subtotal)),
            ),
            SnowFormField(
              label: 'Round Off',
              value: Text(
                  GstCalculator.formatCurrency(order.totals.roundOff)),
            ),
            SnowFormField(
              label: 'Grand Total',
              value: Text(
                GstCalculator.formatCurrency(order.totals.grandTotal),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ],
      relatedLists: [
        SnowRelatedList<OrderItem>(
          title: 'Order Items',
          columns: [
            SnowColumn(
              label: 'Product',
              cellBuilder: (item) => Text(item.name),
            ),
            SnowColumn(
              label: 'Quantity',
              cellBuilder: (item) => Text(item.qtyDisplay),
            ),
            SnowColumn(
              label: 'Unit Price',
              numeric: true,
              cellBuilder: (item) =>
                  Text(GstCalculator.formatCurrency(item.unitPrice)),
            ),
            SnowColumn(
              label: 'Line Total',
              numeric: true,
              cellBuilder: (item) =>
                  Text(GstCalculator.formatCurrency(item.lineTotal)),
            ),
            SnowColumn(
              label: 'Short Qty',
              numeric: true,
              cellBuilder: (item) => item.shortQty > 0
                  ? Text(
                      '${item.shortQty}',
                      style: TextStyle(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  : const Text('-'),
            ),
          ],
          items: order.items,
        ),
        if (order.statusHistory.isNotEmpty)
          SnowRelatedList<StatusChange>(
            title: 'Status History',
            columns: [
              SnowColumn(
                label: 'Status',
                cellBuilder: (sc) =>
                    StatusBadge(status: sc.status.name),
              ),
              SnowColumn(
                label: 'Changed At',
                cellBuilder: (sc) => Text(_dateFmt.format(sc.at)),
              ),
              SnowColumn(
                label: 'Changed By',
                cellBuilder: (sc) {
                  final user = DemoData.allUsers
                      .where((u) => u.uid == sc.byUid)
                      .firstOrNull;
                  return Text(user?.name ?? sc.byUid);
                },
              ),
              SnowColumn(
                label: 'Note',
                cellBuilder: (sc) => Text(sc.note ?? '-'),
              ),
            ],
            items: order.statusHistory,
          ),
      ],
    );
  }

  List<Widget> _buildActions(BuildContext context, Order order) {
    final actions = <Widget>[];
    final nextStatus = order.status.nextStatus;

    if (nextStatus != null) {
      actions.add(
        FilledButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    'Demo: Would advance to "${nextStatus.label}"'),
              ),
            );
          },
          icon: const Icon(Icons.arrow_forward, size: 18),
          label: Text(nextStatus.label),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
        ),
      );
    }

    if (order.status.canCancel) {
      actions.add(
        OutlinedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Demo: Would cancel this order'),
              ),
            );
          },
          icon: const Icon(Icons.cancel_outlined, size: 18),
          label: const Text('Cancel'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
        ),
      );
    }

    return actions;
  }
}
