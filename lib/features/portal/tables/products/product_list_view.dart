import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/product_model.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class ProductListView extends ConsumerStatefulWidget {
  const ProductListView({super.key});

  @override
  ConsumerState<ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends ConsumerState<ProductListView> {
  String _search = '';
  int _sortColumnIndex = 0;
  bool _sortAscending = true;
  int _page = 0;
  int _rowsPerPage = 20;

  String _categoryName(String categoryId) {
    return ref.read(demoCategoriesProvider)
            .where((c) => c.id == categoryId)
            .firstOrNull
            ?.name ??
        categoryId;
  }

  List<Product> get _filtered {
    var list = ref.read(demoProductsProvider);
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((p) {
        return p.name.toLowerCase().contains(q) ||
            _categoryName(p.categoryId).toLowerCase().contains(q);
      }).toList();
    }
    list = List.of(list)..sort(_comparator);
    return list;
  }

  int Function(Product, Product) get _comparator {
    return (a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0:
          cmp = a.name.compareTo(b.name);
        case 1:
          cmp = _categoryName(a.categoryId)
              .compareTo(_categoryName(b.categoryId));
        case 2:
          cmp = a.availability.index.compareTo(b.availability.index);
        case 3:
          cmp = a.variants.length.compareTo(b.variants.length);
        case 4:
          cmp = (a.active ? 1 : 0).compareTo(b.active ? 1 : 0);
        default:
          cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filtered;
    final totalPages = (filtered.length / _rowsPerPage).ceil();
    final pageItems =
        filtered.skip(_page * _rowsPerPage).take(_rowsPerPage).toList();
    final startRecord = filtered.isEmpty ? 0 : _page * _rowsPerPage + 1;
    final endRecord = _page * _rowsPerPage + pageItems.length;

    return Column(
      children: [
        SnowListHeader(
          title: 'Products',
          recordCount: ref.watch(demoProductsProvider).length,
          filteredCount: filtered.length,
          searchHint: 'Search by name, category...',
          searchText: _search,
          onSearchChanged: (v) => setState(() {
            _search = v;
            _page = 0;
          }),
          onClearSearch: () => setState(() {
            _search = '';
            _page = 0;
          }),
          onExportPressed: () => _exportCsv(_filtered),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.inbox_outlined,
                          size: 48,
                          color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(height: 12),
                      Text('No products found',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          )),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      sortColumnIndex: _sortColumnIndex,
                      sortAscending: _sortAscending,
                      showCheckboxColumn: false,
                      headingRowColor: WidgetStatePropertyAll(
                        theme.colorScheme.surfaceContainerLow,
                      ),
                      columns: [
                        DataColumn(
                            label: const Text('Name'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Category'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Availability'),
                            onSort: _onSort),
                        DataColumn(
                            label: const Text('Variants'),
                            numeric: true,
                            onSort: _onSort),
                        DataColumn(
                            label: const Text('Active'), onSort: _onSort),
                      ],
                      rows: pageItems.map((product) {
                        return DataRow(
                          onSelectChanged: (_) {
                            context.go('/portal/products/${product.id}');
                          },
                          cells: [
                            DataCell(Text(
                              product.name,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            )),
                            DataCell(Text(_categoryName(product.categoryId))),
                            DataCell(
                                _availabilityBadge(product.availability)),
                            DataCell(Text('${product.variants.length}')),
                            DataCell(Text(product.active ? 'Yes' : 'No')),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
        ),
        if (filtered.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                top: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                Text('$startRecord–$endRecord of ${filtered.length}',
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(width: 16),
                Text('Rows per page:',
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: _rowsPerPage,
                  underline: const SizedBox.shrink(),
                  isDense: true,
                  items: const [
                    DropdownMenuItem(value: 10, child: Text('10')),
                    DropdownMenuItem(value: 20, child: Text('20')),
                    DropdownMenuItem(value: 50, child: Text('50')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _rowsPerPage = v;
                        _page = 0;
                      });
                    }
                  },
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.first_page, size: 20),
                  onPressed: _page > 0 ? () => setState(() => _page = 0) : null,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_left, size: 20),
                  onPressed: _page > 0 ? () => setState(() => _page--) : null,
                ),
                Text('Page ${_page + 1} of ${totalPages.clamp(1, 999)}',
                    style: theme.textTheme.bodySmall),
                IconButton(
                  icon: const Icon(Icons.chevron_right, size: 20),
                  onPressed: _page < totalPages - 1
                      ? () => setState(() => _page++)
                      : null,
                ),
                IconButton(
                  icon: const Icon(Icons.last_page, size: 20),
                  onPressed: _page < totalPages - 1
                      ? () => setState(() => _page = totalPages - 1)
                      : null,
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _onSort(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });
  }

  void _exportCsv(List<Product> products) {
    CsvExport.download(
      fileName: 'products.csv',
      headers: ['Name', 'Category', 'Availability', 'Variants', 'Active'],
      rows: products.map((p) => [
        p.name,
        _categoryName(p.categoryId),
        p.availability.label,
        '${p.variants.length}',
        p.active ? 'Yes' : 'No',
      ]).toList(),
    );
  }
}

Widget _availabilityBadge(Availability avail) {
  final color = switch (avail) {
    Availability.inStock => Colors.green,
    Availability.lowStock => Colors.orange,
    Availability.outOfStock => Colors.red,
  };
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Text(avail.label,
        style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w600, color: color)),
  );
}
