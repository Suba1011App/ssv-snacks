import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../shared/models/invoice_model.dart';
import '../../../../shared/utils/gst_calculator.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class InvoiceListView extends StatefulWidget {
  const InvoiceListView({super.key});

  @override
  State<InvoiceListView> createState() => _InvoiceListViewState();
}

class _InvoiceListViewState extends State<InvoiceListView> {
  String _search = '';
  int _sortColumnIndex = 0;
  bool _sortAscending = false;
  int _page = 0;
  int _rowsPerPage = 20;

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  List<Invoice> get _filtered {
    var list = DemoData.invoices;
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((inv) {
        return inv.invoiceNo.toLowerCase().contains(q) ||
            inv.orderId.toLowerCase().contains(q);
      }).toList();
    }
    list = List.of(list)..sort(_comparator);
    return list;
  }

  int Function(Invoice, Invoice) get _comparator {
    return (a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0:
          cmp = a.invoiceNo.compareTo(b.invoiceNo);
        case 1:
          cmp = a.orderId.compareTo(b.orderId);
        case 2:
          cmp = a.financialYear.compareTo(b.financialYear);
        case 3:
          cmp = a.totals.grandTotal.compareTo(b.totals.grandTotal);
        case 4:
          cmp = a.issuedAt.compareTo(b.issuedAt);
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
          title: 'Invoices',
          recordCount: DemoData.invoices.length,
          filteredCount: filtered.length,
          searchHint: 'Search by invoice no, order ID...',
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
                      Text('No invoices found',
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
                            label: const Text('Invoice No'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Order ID'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Financial Year'),
                            onSort: _onSort),
                        DataColumn(
                            label: const Text('Grand Total'),
                            numeric: true,
                            onSort: _onSort),
                        DataColumn(
                            label: const Text('Issued At'), onSort: _onSort),
                      ],
                      rows: pageItems.map((inv) {
                        return DataRow(
                          onSelectChanged: (_) {
                            context.go('/portal/invoices/${inv.id}');
                          },
                          cells: [
                            DataCell(Text(
                              inv.invoiceNo,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            )),
                            DataCell(Text(
                              inv.orderId,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                              ),
                            )),
                            DataCell(Text(inv.financialYear)),
                            DataCell(Text(GstCalculator.formatCurrency(
                                inv.totals.grandTotal))),
                            DataCell(Text(
                              _dateFmt.format(inv.issuedAt),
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

  void _exportCsv(List<Invoice> invoices) {
    CsvExport.download(
      fileName: 'invoices.csv',
      headers: ['Invoice No', 'Order ID', 'Financial Year', 'Grand Total', 'Issued At'],
      rows: invoices.map((inv) => [
        inv.invoiceNo,
        inv.orderId,
        inv.financialYear,
        inv.totals.grandTotal.toStringAsFixed(2),
        _dateFmt.format(inv.issuedAt),
      ]).toList(),
    );
  }
}
