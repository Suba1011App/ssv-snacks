import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/product_model.dart';
import '../../../../shared/utils/gst_calculator.dart';
import '../../../../shared/widgets/snow_form_view.dart';
import '../../../../shared/widgets/snow_related_list.dart';
import '../../../../shared/widgets/snow_table_view.dart';

class ProductFormView extends ConsumerWidget {
  final String productId;
  const ProductFormView({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final product =
        ref.watch(demoProductsProvider).where((p) => p.id == productId).firstOrNull;

    if (product == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text('Product not found', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('ID: $productId',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      );
    }

    final categoryName = ref.watch(demoCategoriesProvider)
            .where((c) => c.id == product.categoryId)
            .firstOrNull
            ?.name ??
        product.categoryId;

    final availColor = switch (product.availability) {
      Availability.inStock => Colors.green,
      Availability.lowStock => Colors.orange,
      Availability.outOfStock => Colors.red,
    };

    return SnowFormView(
      title: product.name,
      onBack: () => context.go('/portal/products'),
      sections: [
        SnowFormSection(
          title: 'Product Information',
          fields: [
            SnowFormField(
              label: 'Product Name',
              value: Text(product.name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            SnowFormField(
              label: 'Category',
              value: Text(categoryName),
            ),
            SnowFormField(
              label: 'Availability',
              value: Text(product.availability.label,
                  style: TextStyle(
                      color: availColor, fontWeight: FontWeight.w600)),
            ),
            SnowFormField(
              label: 'Active',
              value: Text(product.active ? 'Yes' : 'No'),
            ),
          ],
        ),
      ],
      relatedLists: [
        SnowRelatedList<Variant>(
          title: 'Variants',
          columns: [
            SnowColumn(
              label: 'Pack Label',
              cellBuilder: (v) => Text(v.packLabel),
            ),
            SnowColumn(
              label: 'SKU',
              cellBuilder: (v) => Text(v.sku,
                  style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w500)),
            ),
            SnowColumn(
              label: 'Pkts/Carton',
              numeric: true,
              cellBuilder: (v) => Text('${v.packetsPerCarton}'),
            ),
            SnowColumn(
              label: 'Price',
              numeric: true,
              cellBuilder: (v) =>
                  Text(GstCalculator.formatCurrency(v.price)),
            ),
            SnowColumn(
              label: 'MRP',
              numeric: true,
              cellBuilder: (v) => Text(GstCalculator.formatCurrency(v.mrp)),
            ),
            SnowColumn(
              label: 'Carton Price',
              numeric: true,
              cellBuilder: (v) =>
                  Text(GstCalculator.formatCurrency(v.cartonPrice)),
            ),
          ],
          items: product.variants,
        ),
      ],
    );
  }
}
