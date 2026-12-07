import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/stock_model.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class StockListView extends ConsumerStatefulWidget {
  const StockListView({super.key});

  @override
  ConsumerState<StockListView> createState() => _StockListViewState();
}

class _StockListViewState extends ConsumerState<StockListView> {
  String _search = '';
  int _sortColumnIndex = 0;
  bool _sortAscending = true;
  int _page = 0;
  int _rowsPerPage = 20;

  List<Stock> get _filtered {
    var list = ref.read(demoStockProvider);
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((s) => s.stockKey.toLowerCase().contains(q)).toList();
    }
    list = List.of(list)..sort(_comparator);
    return list;
  }

  int Function(Stock, Stock) get _comparator {
    return (a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0: cmp = a.stockKey.compareTo(b.stockKey);
        case 1: cmp = a.onHand.compareTo(b.onHand);
        case 2: cmp = a.reserved.compareTo(b.reserved);
        case 3: cmp = a.available.compareTo(b.available);
        case 4: cmp = a.lowStockLevel.compareTo(b.lowStockLevel);
        default: cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filtered;
    final totalPages = (filtered.length / _rowsPerPage).ceil();
    final pageItems = filtered.skip(_page * _rowsPerPage).take(_rowsPerPage).toList();
    final startRecord = filtered.isEmpty ? 0 : _page * _rowsPerPage + 1;
    final endRecord = _page * _rowsPerPage + pageItems.length;

    return Column(
      children: [
        SnowListHeader(
          title: 'Stock Levels',
          recordCount: ref.watch(demoStockProvider).length,
          filteredCount: filtered.length,
          searchHint: 'Search by stock key...',
          searchText: _search,
          onSearchChanged: (v) => setState(() { _search = v; _page = 0; }),
          onClearSearch: () => setState(() { _search = ''; _page = 0; }),
          onExportPressed: () => _exportCsv(_filtered),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.inbox_outlined, size: 48, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text('No stock records found', style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ]))
              : SingleChildScrollView(child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    sortColumnIndex: _sortColumnIndex,
                    sortAscending: _sortAscending,
                    showCheckboxColumn: false,
                    headingRowColor: WidgetStatePropertyAll(theme.colorScheme.surfaceContainerLow),
                    columns: [
                      DataColumn(label: const Text('Stock Key'), onSort: _onSort),
                      DataColumn(label: const Text('On Hand'), numeric: true, onSort: _onSort),
                      DataColumn(label: const Text('Reserved'), numeric: true, onSort: _onSort),
                      DataColumn(label: const Text('Available'), numeric: true, onSort: _onSort),
                      DataColumn(label: const Text('Low Level'), numeric: true, onSort: _onSort),
                      const DataColumn(label: Text('Status')),
                    ],
                    rows: pageItems.map((stock) => DataRow(
                      onSelectChanged: (_) => context.go('/portal/stock/${stock.stockKey}'),
                      cells: [
                        DataCell(Text(stock.stockKey, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500))),
                        DataCell(Text('${stock.onHand}')),
                        DataCell(Text('${stock.reserved}')),
                        DataCell(Text('${stock.available}')),
                        DataCell(Text('${stock.lowStockLevel}')),
                        DataCell(_stockStatusBadge(stock)),
                      ],
                    )).toList(),
                  ),
                )),
        ),
        if (filtered.isNotEmpty)
          _PaginationBar(
            start: startRecord, end: endRecord, total: filtered.length,
            page: _page, totalPages: totalPages, rowsPerPage: _rowsPerPage,
            onRowsChanged: (v) => setState(() { _rowsPerPage = v; _page = 0; }),
            onPageChanged: (p) => setState(() => _page = p),
          ),
      ],
    );
  }

  void _onSort(int columnIndex, bool ascending) {
    setState(() { _sortColumnIndex = columnIndex; _sortAscending = ascending; });
  }

  void _exportCsv(List<Stock> stocks) {
    CsvExport.download(
      fileName: 'stock_levels.csv',
      headers: ['Stock Key', 'On Hand', 'Reserved', 'Available', 'Low Level', 'Status'],
      rows: stocks.map((s) => [
        s.stockKey,
        '${s.onHand}',
        '${s.reserved}',
        '${s.available}',
        '${s.lowStockLevel}',
        s.isOutOfStock ? 'Out of Stock' : s.isLowStock ? 'Low Stock' : 'In Stock',
      ]).toList(),
    );
  }
}

Widget _stockStatusBadge(Stock stock) {
  final String label;
  final Color color;
  if (stock.isOutOfStock) { label = 'Out of Stock'; color = Colors.red; }
  else if (stock.isLowStock) { label = 'Low Stock'; color = Colors.orange; }
  else { label = 'In Stock'; color = Colors.green; }
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
    child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
  );
}

class _PaginationBar extends StatelessWidget {
  final int start, end, total, page, totalPages, rowsPerPage;
  final ValueChanged<int> onRowsChanged, onPageChanged;
  const _PaginationBar({required this.start, required this.end, required this.total, required this.page, required this.totalPages, required this.rowsPerPage, required this.onRowsChanged, required this.onPageChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(color: theme.colorScheme.surface, border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant))),
      child: Row(children: [
        Text('$start–$end of $total', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(width: 16),
        Text('Rows per page:', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(width: 8),
        DropdownButton<int>(value: rowsPerPage, underline: const SizedBox.shrink(), isDense: true,
          items: const [DropdownMenuItem(value: 10, child: Text('10')), DropdownMenuItem(value: 20, child: Text('20')), DropdownMenuItem(value: 50, child: Text('50'))],
          onChanged: (v) { if (v != null) onRowsChanged(v); }),
        const Spacer(),
        IconButton(icon: const Icon(Icons.first_page, size: 20), onPressed: page > 0 ? () => onPageChanged(0) : null),
        IconButton(icon: const Icon(Icons.chevron_left, size: 20), onPressed: page > 0 ? () => onPageChanged(page - 1) : null),
        Text('Page ${page + 1} of ${totalPages.clamp(1, 999)}', style: theme.textTheme.bodySmall),
        IconButton(icon: const Icon(Icons.chevron_right, size: 20), onPressed: page < totalPages - 1 ? () => onPageChanged(page + 1) : null),
        IconButton(icon: const Icon(Icons.last_page, size: 20), onPressed: page < totalPages - 1 ? () => onPageChanged(totalPages - 1) : null),
      ]),
    );
  }
}
