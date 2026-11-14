import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/utils/gst_calculator.dart';
import '../../../shared/widgets/gst_breakup_card.dart';
import '../../../shared/widgets/status_badge.dart';
import '../providers/order_providers.dart';
import '../widgets/order_timeline.dart';

class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: orderAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (doc) {
          if (!doc.exists) return const Center(child: Text('Order not found'));
          final data = doc.data() as Map<String, dynamic>;
          return _Body(orderId: orderId, data: data);
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final String orderId;
  final Map<String, dynamic> data;

  const _Body({required this.orderId, required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = (data['items'] as List<dynamic>?) ?? [];
    final totals = data['totals'] as Map<String, dynamic>? ?? {};
    final status = data['status'] as String? ?? 'placed';
    final statusHistory = (data['statusHistory'] as List<dynamic>?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList() ??
        [];
    final retailerSnap =
        data['retailerSnapshot'] as Map<String, dynamic>? ?? {};
    final canCancel = status == 'placed';
    final canDownloadInvoice =
        status == 'dispatched' || status == 'delivered';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(data['orderNo'] ?? 'Processing...',
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    StatusBadge(status: status),
                  ],
                ),
                if (retailerSnap['shopName'] != null) ...[
                  const SizedBox(height: 12),
                  Text(retailerSnap['shopName'].toString(),
                      style: theme.textTheme.titleSmall),
                  if (retailerSnap['address'] != null)
                    Text(retailerSnap['address'].toString(),
                        style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Order Timeline',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: OrderTimeline(
                currentStatus: status, statusHistory: statusHistory),
          ),
        ),
        const SizedBox(height: 16),
        Text('Items',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: items.map((item) {
                final m = item as Map<String, dynamic>;
                final shortQty = m['shortQty'] ?? 0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m['name'] ?? '',
                                style: theme.textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w500)),
                            Text(
                              '${m['cartons'] ?? 0} ctn + ${m['packets'] ?? 0} pkt '
                              '(${m['qty'] ?? 0} pkt) × ₹${(m['unitPrice'] ?? 0).toStringAsFixed(2)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant),
                            ),
                            if ((shortQty as num) > 0)
                              Text('Short: $shortQty pkt',
                                  style: theme.textTheme.bodySmall
                                      ?.copyWith(color: theme.colorScheme.error)),
                          ],
                        ),
                      ),
                      Text('₹${(m['lineTotal'] ?? 0).toStringAsFixed(2)}',
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        GstBreakupCard(
          totals: OrderTotalsResult(
            taxable: (totals['taxable'] ?? 0).toDouble(),
            cgst: (totals['cgst'] ?? 0).toDouble(),
            sgst: (totals['sgst'] ?? 0).toDouble(),
            igst: (totals['igst'] ?? 0).toDouble(),
            roundOff: (totals['roundOff'] ?? 0).toDouble(),
            grandTotal: (totals['grandTotal'] ?? 0).toInt(),
          ),
        ),
        const SizedBox(height: 16),
        if (canDownloadInvoice)
          FilledButton.icon(
            onPressed: () => _downloadInvoice(context),
            icon: const Icon(Icons.download),
            label: const Text('Download Invoice'),
            style:
                FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
        if (canCancel) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _cancelOrder(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: theme.colorScheme.error,
            ),
            child: const Text('Cancel Order'),
          ),
        ],
        if (data['cancelReason'] != null) ...[
          const SizedBox(height: 16),
          Card(
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: theme.colorScheme.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Cancelled: ${data['cancelReason']}',
                        style: TextStyle(
                            color: theme.colorScheme.onErrorContainer)),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 32),
      ],
    );
  }

  Future<void> _downloadInvoice(BuildContext context) async {
    final invoiceId = data['invoiceId'] as String?;
    if (invoiceId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invoice not yet generated')));
      return;
    }
    // TODO: Open PDF from Firebase Storage URL
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Opening invoice...')));
    }
  }

  Future<void> _cancelOrder(BuildContext context) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Are you sure you want to cancel this order?'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                  labelText: 'Reason (optional)',
                  border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Keep Order')),
          FilledButton(
            onPressed: () => Navigator.pop(
                ctx,
                controller.text.trim().isEmpty
                    ? 'Retailer request'
                    : controller.text.trim()),
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );

    if (reason == null || !context.mounted) return;

    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({
        'status': 'cancelled',
        'cancelReason': reason,
        'updatedAt': FieldValue.serverTimestamp(),
        'statusHistory': FieldValue.arrayUnion([
          {
            'status': 'cancelled',
            'at': Timestamp.now(),
            'byUid': FirebaseAuth.instance.currentUser?.uid,
            'note': reason,
          }
        ]),
      });
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to cancel: $e')));
      }
    }
  }
}
