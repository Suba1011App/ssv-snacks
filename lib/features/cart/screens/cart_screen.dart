import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_labels.dart';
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

    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppLabels.navCart)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_cart_outlined, size: 64,
                  color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(height: 16),
              Text(AppLabels.cartEmpty,
                  style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 8),
              const Text(AppLabels.cartEmptyHint),
            ],
          ),
        ),
      );
    }

    final grandTotal = breakup['grandTotal'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text('${AppLabels.navCart} (${cart.length} ${AppLabels.orderItems})'),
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
                    subtotal: breakup['subtotal'] ?? 0,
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
                      Text(AppLabels.grandTotal, style: theme.textTheme.titleMedium),
                      Text('${AppLabels.currencySymbol}${grandTotal.toStringAsFixed(0)}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          )),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      ref.read(cartProvider.notifier).clear();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Order placed successfully!')),
                      );
                    },
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52)),
                    child: const Text(AppLabels.placeOrder),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItemTile extends ConsumerWidget {
  final CartItem item;

  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final lineTotal = item.totalPackets * item.unitPrice;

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
                        '${AppLabels.currencySymbol}${item.unitPrice.toStringAsFixed(2)}${AppLabels.pricePerPacket} × ${item.totalPackets} pkt',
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
                Text('${AppLabels.currencySymbol}${lineTotal.toStringAsFixed(2)}',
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
