import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/utils/gst_calculator.dart';
import '../../../shared/widgets/gst_breakup_card.dart';
import '../../../shared/widgets/quantity_stepper.dart';
import '../providers/cart_providers.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cart = ref.watch(cartProvider);
    final breakup = ref.watch(cartGstBreakupProvider);
    final minOrderAsync = ref.watch(minOrderValueProvider);

    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_cart_outlined, size: 64,
                  color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(height: 16),
              Text('Your cart is empty',
                  style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 8),
              const Text('Browse the catalog to add items'),
            ],
          ),
        ),
      );
    }

    final grandTotal = breakup['grandTotal'] ?? 0;
    final minOrder = minOrderAsync.valueOrNull ?? 0;
    final belowMinimum = minOrder > 0 && grandTotal < minOrder;

    return Scaffold(
      appBar: AppBar(
        title: Text('Cart (${cart.length} items)'),
        actions: [
          TextButton(
            onPressed: () => ref.read(cartProvider.notifier).clear(),
            child: const Text('Clear'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...cart.values.map((item) => _CartItemTile(item: item)),
                const SizedBox(height: 16),
                GstBreakupCard(
                  totals: OrderTotalsResult(
                    taxable: breakup['taxable'] ?? 0,
                    cgst: breakup['cgst'] ?? 0,
                    sgst: breakup['sgst'] ?? 0,
                    igst: 0,
                    roundOff: breakup['roundOff'] ?? 0,
                    grandTotal: (breakup['grandTotal'] ?? 0).round(),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Grand Total', style: theme.textTheme.titleMedium),
                      Text('₹${grandTotal.toStringAsFixed(0)}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          )),
                    ],
                  ),
                  if (belowMinimum) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Minimum order: ₹${minOrder.toStringAsFixed(0)} '
                      '(₹${(minOrder - grandTotal).toStringAsFixed(0)} more needed)',
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed:
                        belowMinimum ? null : () => _confirmAndPlace(context, ref),
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52)),
                    child: const Text('Place Order'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmAndPlace(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Order'),
        content: const Text(
            'Place this order? The final price will be confirmed by the server.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Place Order')),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      final placeOrder = ref.read(placeOrderProvider);
      await placeOrder();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Order placed successfully!')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to place order: $e')));
      }
    }
  }
}

class _CartItemTile extends ConsumerWidget {
  final CartItem item;

  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final line = GstCalculator.calculateLineItem(
      qty: item.totalPackets,
      unitPrice: item.unitPrice,
      gstRate: item.gstRate,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${item.productName} ${item.packLabel}'.trim(),
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(
                        '₹${item.unitPrice.toStringAsFixed(2)}/pkt × ${item.totalPackets} pkt',
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () =>
                      ref.read(cartProvider.notifier).removeItem(item.key),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                QuantityStepper(
                  cartons: item.cartons,
                  packets: item.packets,
                  packetsPerCarton: item.packetsPerCarton,
                  onChanged: (cartons, packets) {
                    if (cartons == 0 && packets == 0) {
                      ref.read(cartProvider.notifier).removeItem(item.key);
                    } else {
                      ref.read(cartProvider.notifier).updateQuantity(
                          item.key, cartons: cartons, packets: packets);
                    }
                  },
                ),
                const Spacer(),
                Text('₹${line.lineTotal.toStringAsFixed(2)}',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
