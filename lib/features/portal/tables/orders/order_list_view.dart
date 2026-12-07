import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../app.dart' show firestoreServiceProvider;
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/order_model.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/utils/gst_calculator.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class OrderListView extends ConsumerStatefulWidget {
  const OrderListView({super.key});

  @override
  ConsumerState<OrderListView> createState() => _OrderListViewState();
}

class _OrderListViewState extends ConsumerState<OrderListView> {
  String _search = '';
  int _sortColumnIndex = 0;
  bool _sortAscending = false;
  int _page = 0;
  int _rowsPerPage = 20;

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  List<Order> _filter(List<Order> orders) {
    var list = orders;
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((o) {
        return o.orderNo.toLowerCase().contains(q) ||
            (o.retailerSnapshot['shopName'] as String? ?? '')
                .toLowerCase()
                .contains(q) ||
            o.status.label.toLowerCase().contains(q) ||
            (o.assignedRepName ?? '').toLowerCase().contains(q);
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
          cmp = (a.assignedRepName ?? '').compareTo(b.assignedRepName ?? '');
        case 4:
          cmp = a.items.length.compareTo(b.items.length);
        case 5:
          cmp = a.totals.grandTotal.compareTo(b.totals.grandTotal);
        case 6:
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
    final allOrders = ref.watch(demoOrdersProvider);
    final reps = ref.watch(demoRepsProvider);
    final isFirebase = ref.watch(isFirebaseModeProvider);
    final filtered = _filter(allOrders);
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
          recordCount: allOrders.length,
          filteredCount: filtered.length,
          searchHint: 'Search by order no, retailer, status, rep...',
          searchText: _search,
          onSearchChanged: (v) => setState(() {
            _search = v;
            _page = 0;
          }),
          onClearSearch: () => setState(() {
            _search = '';
            _page = 0;
          }),
          onExportPressed: () => _exportCsv(filtered),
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
                          label: const Text('Assigned To'),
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
                            DataCell(
                              _AssignedRepCell(
                                order: order,
                                reps: reps,
                                isFirebase: isFirebase,
                              ),
                            ),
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
      headers: ['Order No', 'Retailer', 'Status', 'Assigned To', 'Items', 'Total', 'Created'],
      rows: orders.map((o) => [
        o.orderNo,
        o.retailerSnapshot['shopName'] as String? ?? '',
        o.status.label,
        o.assignedRepName ?? '',
        '${o.items.length}',
        o.totals.grandTotal.toStringAsFixed(2),
        _dateFmt.format(o.createdAt),
      ]).toList(),
    );
  }
}

class _AssignedRepCell extends ConsumerWidget {
  final Order order;
  final List<dynamic> reps;
  final bool isFirebase;

  const _AssignedRepCell({
    required this.order,
    required this.reps,
    required this.isFirebase,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (order.assignedRepName != null && order.assignedRepName!.isNotEmpty) {
      return InkWell(
        onTap: isFirebase ? () => _showAssignDialog(context, ref) : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person, size: 14, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 4),
            Text(order.assignedRepName!),
          ],
        ),
      );
    }

    return InkWell(
      onTap: isFirebase ? () => _showAssignDialog(context, ref) : null,
      child: Text(
        'Assign',
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }

  void _showAssignDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Assign ${order.orderNo}'),
          content: SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final rep in reps)
                  ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person, size: 20)),
                    title: Text((rep as dynamic).name as String),
                    selected: order.assignedRepId == (rep as dynamic).uid,
                    onTap: () async {
                      final svc = ref.read(firestoreServiceProvider);
                      await svc.assignOrder(
                        orderId: order.id,
                        orderNo: order.orderNo,
                        repId: (rep as dynamic).uid as String,
                        repName: (rep as dynamic).name as String,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Assigned to ${(rep as dynamic).name}')),
                        );
                      }
                    },
                  ),
                if (reps.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No sales reps found. Add reps first.'),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ],
        );
      },
    );
  }
}
