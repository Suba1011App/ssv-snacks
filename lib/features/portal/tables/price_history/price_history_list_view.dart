import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../shared/models/price_history_model.dart';
import '../../../../shared/utils/gst_calculator.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class PriceHistoryListView extends StatefulWidget {
  const PriceHistoryListView({super.key});

  @override
  State<PriceHistoryListView> createState() => _PriceHistoryListViewState();
}

class _PriceHistoryListViewState extends State<PriceHistoryListView> {
  String _search = '';
  int _sortColumnIndex = 6;
  bool _sortAscending = false;
  int _page = 0;
  int _rowsPerPage = 20;

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  String _productName(String productId) {
    return DemoData.products
            .where((p) => p.id == productId)
            .firstOrNull
            ?.name ??
        productId;
  }

  String _variantLabel(String productId, String variantId) {
    final product =
        DemoData.products.where((p) => p.id == productId).firstOrNull;
    if (product == null) return variantId;
    return product.variants
            .where((v) => v.variantId == variantId)
            .firstOrNull
            ?.packLabel ??
        variantId;
  }

  String _userName(String uid) {
    return DemoData.allUsers.where((u) => u.uid == uid).firstOrNull?.name ??
        uid;
  }

  List<PriceHistory> get _filtered {
    var list = DemoData.priceHistory;
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((ph) {
        final pName = _productName(ph.productId).toLowerCase();
        final vLabel =
            _variantLabel(ph.productId, ph.variantId).toLowerCase();
        return pName.contains(q) || vLabel.contains(q);
      }).toList();
    }
    list = List.of(list)..sort(_comparator);
    return list;
  }

  int Function(PriceHistory, PriceHistory) get _comparator {
    return (a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0:
          cmp = _productName(a.productId)
              .compareTo(_productName(b.productId));
        case 1:
          cmp = _variantLabel(a.productId, a.variantId)
              .compareTo(_variantLabel(b.productId, b.variantId));
        case 2:
          cmp = a.oldPrice.compareTo(b.oldPrice);
        case 3:
          cmp = a.newPrice.compareTo(b.newPrice);
        case 4:
          cmp = (a.newPrice - a.oldPrice).compareTo(b.newPrice - b.oldPrice);
        case 5:
          cmp = _userName(a.byUid).compareTo(_userName(b.byUid));
        case 6:
          cmp = a.at.compareTo(b.at);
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
          title: 'Price History',
          recordCount: DemoData.priceHistory.length,
          filteredCount: filtered.length,
          searchHint: 'Search by product, variant...',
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
                      Text('No price history found',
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
                            label: const Text('Product'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Variant'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Old Price'),
                            numeric: true,
                            onSort: _onSort),
                        DataColumn(
                            label: const Text('New Price'),
                            numeric: true,
                            onSort: _onSort),
                        DataColumn(
                            label: const Text('Change'),
                            numeric: true,
                            onSort: _onSort),
                        DataColumn(
                            label: const Text('Changed By'),
                            onSort: _onSort),
                        DataColumn(
                            label: const Text('Date'), onSort: _onSort),
                      ],
                      rows: pageItems.map((ph) {
                        final change = ph.newPrice - ph.oldPrice;
                        final isIncrease = change >= 0;
                        return DataRow(
                          onSelectChanged: (_) {
                            context.go('/portal/price-history/${ph.id}');
                          },
                          cells: [
                            DataCell(Text(_productName(ph.productId))),
                            DataCell(Text(
                                _variantLabel(ph.productId, ph.variantId))),
                            DataCell(Text(
                                GstCalculator.formatCurrency(ph.oldPrice))),
                            DataCell(Text(
                                GstCalculator.formatCurrency(ph.newPrice))),
                            DataCell(Text(
                              '${isIncrease ? '+' : ''}${GstCalculator.formatCurrency(change)}',
                              style: TextStyle(
                                color: isIncrease ? Colors.green : Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            )),
                            DataCell(Text(_userName(ph.byUid))),
                            DataCell(Text(
                              _dateFmt.format(ph.at),
                              style: theme.textTheme.bodySmall,
                            )),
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
                Text(
                  '$startRecord–$endRecord of ${filtered.length}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.first_page, size: 20),
                  onPressed:
                      _page > 0 ? () => setState(() => _page = 0) : null,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_left, size: 20),
                  onPressed:
                      _page > 0 ? () => setState(() => _page--) : null,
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

  void _exportCsv(List<PriceHistory> history) {
    CsvExport.download(
      fileName: 'price_history.csv',
      headers: ['Product', 'Variant', 'Old Price', 'New Price', 'Change', 'Changed By', 'Date'],
      rows: history.map((ph) {
        final change = ph.newPrice - ph.oldPrice;
        return [
          _productName(ph.productId),
          _variantLabel(ph.productId, ph.variantId),
          ph.oldPrice.toStringAsFixed(2),
          ph.newPrice.toStringAsFixed(2),
          change.toStringAsFixed(2),
          _userName(ph.byUid),
          _dateFmt.format(ph.at),
        ];
      }).toList(),
    );
  }
}
