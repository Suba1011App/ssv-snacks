import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/product_model.dart';
import '../../../../shared/widgets/snow_form_view.dart';
import '../../../../shared/widgets/snow_related_list.dart';
import '../../../../shared/widgets/snow_table_view.dart';

class CategoryFormView extends ConsumerWidget {
  final String categoryId;
  const CategoryFormView({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final category =
        ref.watch(demoCategoriesProvider).where((c) => c.id == categoryId).firstOrNull;

    if (category == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text('Category not found', style: theme.textTheme.titleMedium),
          ],
        ),
      );
    }

    final products =
        ref.watch(demoProductsProvider).where((p) => p.categoryId == categoryId).toList();

    return SnowFormView(
      title: category.name,
      onBack: () => context.go('/portal/categories'),
      sections: [
        SnowFormSection(
          title: 'Category Information',
          fields: [
            SnowFormField(
              label: 'Name',
              value: Text(category.name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            SnowFormField(
              label: 'Sort Order',
              value: Text('${category.sortOrder}'),
            ),
            SnowFormField(
              label: 'Active',
              value: Text(category.active ? 'Yes' : 'No'),
            ),
          ],
        ),
      ],
      relatedLists: [
        SnowRelatedList<Product>(
          title: 'Products',
          columns: [
            SnowColumn(
              label: 'Name',
              cellBuilder: (p) => Text(p.name,
                  style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w500)),
            ),
            SnowColumn(
              label: 'Availability',
              cellBuilder: (p) {
                final color = switch (p.availability) {
                  Availability.inStock => Colors.green,
                  Availability.lowStock => Colors.orange,
                  Availability.outOfStock => Colors.red,
                };
                return Text(p.availability.label,
                    style: TextStyle(
                        color: color, fontWeight: FontWeight.w600));
              },
            ),
            SnowColumn(
              label: 'Variants',
              numeric: true,
              cellBuilder: (p) => Text('${p.variants.length}'),
            ),
          ],
          items: products,
          onRowTap: (p) => context.go('/portal/products/${p.id}'),
        ),
      ],
    );
  }
}
