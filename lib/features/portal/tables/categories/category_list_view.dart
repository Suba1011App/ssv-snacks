import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/category_model.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class CategoryListView extends ConsumerStatefulWidget {
  const CategoryListView({super.key});

  @override
  ConsumerState<CategoryListView> createState() => _CategoryListViewState();
}

class _CategoryListViewState extends ConsumerState<CategoryListView> {
  String _search = '';
  int _sortColumnIndex = 0;
  bool _sortAscending = true;

  int _productCount(String categoryId) {
    return ref.read(demoProductsProvider).where((p) => p.categoryId == categoryId).length;
  }

  List<Category> get _filtered {
    var list = ref.read(demoCategoriesProvider);
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((c) => c.name.toLowerCase().contains(q)).toList();
    }
    list = List.of(list)..sort(_comparator);
    return list;
  }

  int Function(Category, Category) get _comparator {
    return (a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0:
          cmp = a.name.compareTo(b.name);
        case 1:
          cmp = a.sortOrder.compareTo(b.sortOrder);
        case 2:
          cmp = (a.active ? 1 : 0).compareTo(b.active ? 1 : 0);
        case 3:
          cmp = _productCount(a.id).compareTo(_productCount(b.id));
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

    return Column(
      children: [
        SnowListHeader(
          title: 'Categories',
          recordCount: ref.watch(demoCategoriesProvider).length,
          filteredCount: filtered.length,
          searchHint: 'Search by name...',
          searchText: _search,
          onSearchChanged: (v) => setState(() => _search = v),
          onClearSearch: () => setState(() => _search = ''),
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
                      Text('No categories found',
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
                            label: const Text('Sort Order'),
                            numeric: true,
                            onSort: _onSort),
                        DataColumn(
                            label: const Text('Active'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Products'),
                            numeric: true,
                            onSort: _onSort),
                      ],
                      rows: filtered.map((cat) {
                        return DataRow(
                          onSelectChanged: (_) {
                            context.go('/portal/categories/${cat.id}');
                          },
                          cells: [
                            DataCell(Text(
                              cat.name,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            )),
                            DataCell(Text('${cat.sortOrder}')),
                            DataCell(Text(cat.active ? 'Yes' : 'No')),
                            DataCell(Text('${_productCount(cat.id)}')),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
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

  void _exportCsv(List<Category> categories) {
    CsvExport.download(
      fileName: 'categories.csv',
      headers: ['Name', 'Sort Order', 'Active', 'Products'],
      rows: categories.map((c) => [
        c.name,
        '${c.sortOrder}',
        c.active ? 'Yes' : 'No',
        '${_productCount(c.id)}',
      ]).toList(),
    );
  }
}
