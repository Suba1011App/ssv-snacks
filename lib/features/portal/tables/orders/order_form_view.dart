import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../app.dart' show firestoreServiceProvider;
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/order_model.dart';
import '../../../../shared/models/rep_model.dart';
import '../../../../shared/utils/gst_calculator.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../../shared/widgets/snow_form_view.dart';
import '../../../../shared/widgets/snow_related_list.dart';
import '../../../../shared/widgets/snow_table_view.dart';

class OrderFormView extends ConsumerWidget {
  final String orderId;
  const OrderFormView({super.key, required this.orderId});

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final orders = ref.watch(demoOrdersProvider);
    final order = orders.where((o) => o.id == orderId).firstOrNull;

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

    final users = ref.watch(demoAllUsersProvider);
    final bookedByUser = users.where((u) => u.uid == order.bookedBy).firstOrNull;
    final reps = ref.watch(demoRepsProvider);
    final isFirebase = ref.watch(isFirebaseModeProvider);

    return SnowFormView(
      title: 'Order ${order.orderNo}',
      titleTrailing: StatusBadge(status: order.status.name),
      onBack: () => context.go('/portal/orders'),
      actions: _buildActions(context, ref, order, isFirebase),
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
              label: 'Assigned To',
              value: _AssignedToDropdown(
                order: order,
                reps: reps,
                isFirebase: isFirebase,
              ),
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
                  final user = users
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

  List<Widget> _buildActions(BuildContext context, WidgetRef ref, Order order, bool isFirebase) {
    final actions = <Widget>[];
    final nextStatus = order.status.nextStatus;

    if (nextStatus != null) {
      actions.add(
        FilledButton.icon(
          onPressed: () async {
            if (isFirebase) {
              final svc = ref.read(firestoreServiceProvider);
              final user = ref.read(demoCurrentUserProvider);
              await svc.updateOrderStatus(
                orderId: order.id,
                newStatus: nextStatus,
                byUid: user.uid,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Order advanced to "${nextStatus.label}"')),
                );
              }
            }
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
          onPressed: () => _showCancelDialog(context, ref, order, isFirebase),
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

  void _showCancelDialog(BuildContext context, WidgetRef ref, Order order, bool isFirebase) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Order'),
        content: TextField(
          controller: reasonCtrl,
          decoration: const InputDecoration(
            labelText: 'Reason for cancellation',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Back')),
          FilledButton(
            onPressed: () async {
              if (isFirebase) {
                final svc = ref.read(firestoreServiceProvider);
                final user = ref.read(demoCurrentUserProvider);
                await svc.cancelOrder(
                  orderId: order.id,
                  byUid: user.uid,
                  reason: reasonCtrl.text.trim().isEmpty ? 'Cancelled by owner' : reasonCtrl.text.trim(),
                );
              }
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Order cancelled')),
                );
              }
            },
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );
  }
}

class _AssignedToDropdown extends ConsumerWidget {
  final Order order;
  final List<Rep> reps;
  final bool isFirebase;

  const _AssignedToDropdown({
    required this.order,
    required this.reps,
    required this.isFirebase,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (reps.isEmpty) {
      return Text(order.assignedRepName ?? 'Not assigned');
    }

    return DropdownButton<String>(
      value: order.assignedRepId,
      hint: const Text('Not assigned – select rep'),
      isExpanded: true,
      underline: const SizedBox.shrink(),
      items: [
        const DropdownMenuItem<String>(
          value: null,
          child: Text('Not assigned'),
        ),
        ...reps.map((rep) => DropdownMenuItem<String>(
          value: rep.id,
          child: Text(rep.name),
        )),
      ],
      onChanged: (repId) async {
        if (!isFirebase) return;
        final svc = ref.read(firestoreServiceProvider);
        if (repId == null) return;
        final rep = reps.firstWhere((r) => r.id == repId);
        await svc.assignOrder(
          orderId: order.id,
          orderNo: order.orderNo,
          repId: rep.uid,
          repName: rep.name,
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Assigned to ${rep.name}')),
          );
        }
      },
    );
  }
}
