import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_labels.dart';
import '../../../shared/widgets/quantity_stepper.dart';
import '../providers/cart_providers.dart';

class CartItemCard extends ConsumerWidget {
  final CartItem item;

  const CartItemCard({super.key, required this.item});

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
                      Text(
                        '${item.productName} ${item.packLabel}'.trim(),
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${AppLabels.currencySymbol}${item.unitPrice.toStringAsFixed(2)}${AppLabels.pricePerPacket} × ${item.totalPackets} pkt',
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
                Text(
                  '${AppLabels.currencySymbol}${lineTotal.toStringAsFixed(2)}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
