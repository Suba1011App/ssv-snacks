import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/widgets/availability_badge.dart';
import '../../../shared/widgets/quantity_stepper.dart';
import '../../cart/providers/cart_providers.dart';
import '../providers/catalog_providers.dart';

class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedCat = ref.watch(selectedCategoryProvider);
    final productsAsync = ref.watch(filteredProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalog'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: (v) =>
                  ref.read(searchQueryProvider.notifier).state = v,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          categoriesAsync.when(
            loading: () => const SizedBox(height: 48),
            error: (_, __) => const SizedBox.shrink(),
            data: (categories) => SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: const Text('All'),
                      selected: selectedCat == null,
                      onSelected: (_) => ref
                          .read(selectedCategoryProvider.notifier)
                          .state = null,
                    ),
                  ),
                  ...categories.map((cat) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FilterChip(
                          label: Text(cat.name),
                          selected: selectedCat == cat.id,
                          onSelected: (_) => ref
                              .read(selectedCategoryProvider.notifier)
                              .state = selectedCat == cat.id ? null : cat.id,
                        ),
                      )),
                ],
              ),
            ),
          ),
          Expanded(
            child: productsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (products) {
                if (products.isEmpty) {
                  return const Center(child: Text('No products found'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: products.length,
                  itemBuilder: (ctx, i) =>
                      _ProductCard(product: products[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends ConsumerWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                AvailabilityBadge(availability: product.availability),
              ],
            ),
            const SizedBox(height: 12),
            ...product.variants.map((variant) => _VariantRow(
                  product: product,
                  variant: variant,
                )),
          ],
        ),
      ),
    );
  }
}

class _VariantRow extends ConsumerWidget {
  final Product product;
  final Variant variant;

  const _VariantRow({required this.product, required this.variant});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cartItems = ref.watch(cartProvider);
    final cartKey = '${product.id}_${variant.variantId}';
    final inCart = cartItems[cartKey];
    final isOutOfStock = product.availability == Availability.outOfStock;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
        ),
      ),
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
                      variant.packLabel,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '₹${variant.price.toStringAsFixed(2)}/pkt',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '₹${(variant.price * variant.packetsPerCarton).toStringAsFixed(2)}/ctn',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'MRP ₹${variant.mrp.toStringAsFixed(2)} · ${variant.packetsPerCarton} pkt/ctn',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (isOutOfStock)
                const Chip(label: Text('Out of stock'))
              else if (inCart == null)
                FilledButton.tonal(
                  onPressed: () {
                    ref.read(cartProvider.notifier).addItem(
                          product: product,
                          variant: variant,
                          cartons: 0,
                          packets: 1,
                        );
                  },
                  child: const Text('Add'),
                )
              else
                QuantityStepper(
                  cartons: inCart.cartons,
                  packets: inCart.packets,
                  packetsPerCarton: variant.packetsPerCarton,
                  onChanged: (cartons, packets) {
                    if (cartons == 0 && packets == 0) {
                      ref.read(cartProvider.notifier).removeItem(cartKey);
                    } else {
                      ref.read(cartProvider.notifier).updateQuantity(
                            cartKey,
                            cartons: cartons,
                            packets: packets,
                          );
                    }
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
