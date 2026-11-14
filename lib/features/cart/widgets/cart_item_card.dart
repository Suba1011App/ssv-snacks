import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/utils/gst_calculator.dart';
import '../../../shared/widgets/quantity_stepper.dart';
import '../providers/cart_providers.dart';

class CartItemCard extends ConsumerWidget {
  final CartItem item;

  const CartItemCard({super.key, required this.item});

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
                      Text(
                        '${item.productName} ${item.packLabel}'.trim(),
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${item.unitPrice.toStringAsFixed(2)}/pkt × ${item.totalPackets} pkt',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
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
                            item.key,
                            cartons: cartons,
                            packets: packets,
                          );
                    }
                  },
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${(line['lineTotal'] ?? 0).toStringAsFixed(2)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Tax: ₹${((line['cgst'] ?? 0) + (line['sgst'] ?? 0)).toStringAsFixed(2)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
