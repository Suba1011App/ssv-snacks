import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../app.dart' show firestoreServiceProvider;
import '../../../core/demo/demo_providers.dart';
import '../../../shared/models/order_model.dart';
import '../../../shared/utils/gst_calculator.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/snow_list_header.dart';

class DispatchQueueView extends ConsumerStatefulWidget {
  const DispatchQueueView({super.key});

  @override
  ConsumerState<DispatchQueueView> createState() => _DispatchQueueViewState();
}

class _DispatchQueueViewState extends ConsumerState<DispatchQueueView> {
  String _search = '';
  int _sortColumnIndex = 0;
  bool _sortAscending = true;

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  List<Order> _dispatchOrders(List<Order> allOrders) {
    return allOrders
        .where((o) =>
            o.status == OrderStatus.confirmed ||
            o.status == OrderStatus.packed)
        .toList();
  }

  List<Order> _filter(List<Order> orders) {
    var list = orders;
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((o) {
        return o.orderNo.toLowerCase().contains(q) ||
            (o.retailerSnapshot['shopName'] as String? ?? '')
                .toLowerCase()
                .contains(q);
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
    final allOrders = ref.watch(demoOrdersProvider);
    final isFirebase = ref.watch(isFirebaseModeProvider);
    final dispatch = _dispatchOrders(allOrders);
    final filtered = _filter(dispatch);

    return Column(
      children: [
        SnowListHeader(
          title: 'Dispatch Queue',
          recordCount: dispatch.length,
          filteredCount: filtered.length,
          searchHint: 'Search by order no, retailer...',
          searchText: _search,
          onSearchChanged: (v) => setState(() => _search = v),
          onClearSearch: () => setState(() => _search = ''),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_outline,
                          size: 48, color: Colors.green),
                      const SizedBox(height: 12),
                      Text('No orders pending dispatch',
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
                            label: const Text('Order No'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Retailer'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Status'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Items'),
                            numeric: true,
                            onSort: _onSort),
                        DataColumn(
                            label: const Text('Total'),
                            numeric: true,
                            onSort: _onSort),
                        DataColumn(
                            label: const Text('Created'), onSort: _onSort),
                        const DataColumn(label: Text('Action')),
                      ],
                      rows: filtered.map((order) {
                        final nextStatus = order.status.nextStatus;
                        final actionLabel =
                            order.status == OrderStatus.confirmed
                                ? 'Pack'
                                : 'Dispatch';
                        final actionIcon =
                            order.status == OrderStatus.confirmed
                                ? Icons.inventory_2
                                : Icons.local_shipping;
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
                            DataCell(Text(GstCalculator.formatCurrency(
                                order.totals.grandTotal))),
                            DataCell(Text(
                              _dateFmt.format(order.createdAt),
                              style: theme.textTheme.bodySmall,
                            )),
                            DataCell(
                              FilledButton.tonalIcon(
                                onPressed: () async {
                                  if (isFirebase && nextStatus != null) {
                                    final svc = ref.read(firestoreServiceProvider);
                                    final user = ref.read(demoCurrentUserProvider);
                                    await svc.updateOrderStatus(
                                      orderId: order.id,
                                      newStatus: nextStatus,
                                      byUid: user.uid,
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('${order.orderNo} → ${nextStatus.label}')),
                                      );
                                    }
                                  }
                                },
                                icon: Icon(actionIcon, size: 16),
                                label: Text(actionLabel),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(0, 32),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  textStyle: theme.textTheme.labelSmall,
                                ),
                              ),
                            ),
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
}
