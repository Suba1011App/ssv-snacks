import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../shared/models/order_model.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/utils/gst_calculator.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class OrderListView extends StatefulWidget {
  const OrderListView({super.key});

  @override
  State<OrderListView> createState() => _OrderListViewState();
}

class _OrderListViewState extends State<OrderListView> {
  String _search = '';
  int _sortColumnIndex = 0;
  bool _sortAscending = false;
  int _page = 0;
  int _rowsPerPage = 20;

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  List<Order> get _filtered {
    var list = DemoData.orders;
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((o) {
        return o.orderNo.toLowerCase().contains(q) ||
            (o.retailerSnapshot['shopName'] as String? ?? '')
                .toLowerCase()
                .contains(q) ||
            o.status.label.toLowerCase().contains(q);
      }).toList();
    }
    list = List.of(list)..sort(_comparator);
    return list;
  }

  int Function(Order, Order) get _comparator {
    return (a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0:
          cmp = a.orderNo.compareTo(b.orderNo);
        case 1:
          cmp = (a.retailerSnapshot['shopName'] as String? ?? '')
              .compareTo(b.retailerSnapshot['shopName'] as String? ?? '');
        case 2:
          cmp = a.status.index.compareTo(b.status.index);
        case 3:
          cmp = a.items.length.compareTo(b.items.length);
        case 4:
          cmp = a.totals.grandTotal.compareTo(b.totals.grandTotal);
        case 5:
          cmp = a.createdAt.compareTo(b.createdAt);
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
    final pageItems = filtered
        .skip(_page * _rowsPerPage)
        .take(_rowsPerPage)
        .toList();
    final startRecord = filtered.isEmpty ? 0 : _page * _rowsPerPage + 1;
    final endRecord = (_page * _rowsPerPage + pageItems.length);

    return Column(
      children: [
        SnowListHeader(
          title: 'All Orders',
          recordCount: DemoData.orders.length,
          filteredCount: filtered.length,
          searchHint: 'Search by order no, retailer, status...',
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
                      Text('No orders found',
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
                          label: const Text('Order No'),
                          onSort: _onSort,
                        ),
                        DataColumn(
                          label: const Text('Retailer'),
                          onSort: _onSort,
                        ),
                        DataColumn(
                          label: const Text('Status'),
                          onSort: _onSort,
                        ),
                        DataColumn(
                          label: const Text('Items'),
                          numeric: true,
                          onSort: _onSort,
                        ),
                        DataColumn(
                          label: const Text('Total'),
                          numeric: true,
                          onSort: _onSort,
                        ),
                        DataColumn(
                          label: const Text('Created'),
                          onSort: _onSort,
                        ),
                      ],
                      rows: pageItems.map((order) {
                        return DataRow(
                          onSelectChanged: (_) {
                            context.go('/portal/orders/${order.id}');
                          },
                          cells: [
                            DataCell(Text(
                              order.orderNo,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            )),
                            DataCell(Text(
                              order.retailerSnapshot['shopName']
                                      as String? ??
                                  '',
                            )),
                            DataCell(
                                StatusBadge(status: order.status.name)),
                            DataCell(Text('${order.items.length}')),
                            DataCell(Text(
                              GstCalculator.formatCurrency(
                                  order.totals.grandTotal),
                            )),
                            DataCell(Text(
                              _dateFmt.format(order.createdAt),
                              style: theme.textTheme.bodySmall,
                            )),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
        ),
        // Pagination bar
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
                const SizedBox(width: 16),
                Text(
                  'Rows per page:',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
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
                    if (v != null) setState(() {
                      _rowsPerPage = v;
                      _page = 0;
                    });
                  },
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.first_page, size: 20),
                  onPressed: _page > 0
                      ? () => setState(() => _page = 0)
                      : null,
                  tooltip: 'First page',
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_left, size: 20),
                  onPressed: _page > 0
                      ? () => setState(() => _page--)
                      : null,
                  tooltip: 'Previous page',
                ),
                Text(
                  'Page ${_page + 1} of ${totalPages.clamp(1, 999)}',
                  style: theme.textTheme.bodySmall,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, size: 20),
                  onPressed: _page < totalPages - 1
                      ? () => setState(() => _page++)
                      : null,
                  tooltip: 'Next page',
                ),
                IconButton(
                  icon: const Icon(Icons.last_page, size: 20),
                  onPressed: _page < totalPages - 1
                      ? () => setState(() => _page = totalPages - 1)
                      : null,
                  tooltip: 'Last page',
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

  void _exportCsv(List<Order> orders) {
    CsvExport.download(
      fileName: 'orders.csv',
      headers: ['Order No', 'Retailer', 'Status', 'Items', 'Total', 'Created'],
      rows: orders.map((o) => [
        o.orderNo,
        o.retailerSnapshot['shopName'] as String? ?? '',
        o.status.label,
        '${o.items.length}',
        o.totals.grandTotal.toStringAsFixed(2),
        _dateFmt.format(o.createdAt),
      ]).toList(),
    );
  }
}
