import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/retailer_model.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class RetailerListView extends ConsumerStatefulWidget {
  const RetailerListView({super.key});

  @override
  ConsumerState<RetailerListView> createState() => _RetailerListViewState();
}

class _RetailerListViewState extends ConsumerState<RetailerListView> {
  String _search = '';
  int _sortColumnIndex = 0;
  bool _sortAscending = true;
  int _page = 0;
  int _rowsPerPage = 20;

  String _repName(String repId) {
    return ref.read(demoRepsProvider)
            .where((r) => r.id == repId)
            .firstOrNull
            ?.name ??
        repId;
  }

  List<Retailer> get _filtered {
    var list = ref.read(demoRetailersProvider);
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((r) {
        return r.shopName.toLowerCase().contains(q) ||
            r.ownerName.toLowerCase().contains(q) ||
            r.area.toLowerCase().contains(q);
      }).toList();
    }
    list = List.of(list)..sort(_comparator);
    return list;
  }

  int Function(Retailer, Retailer) get _comparator {
    return (a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0:
          cmp = a.shopName.compareTo(b.shopName);
        case 1:
          cmp = a.ownerName.compareTo(b.ownerName);
        case 2:
          cmp = a.phone.compareTo(b.phone);
        case 3:
          cmp = a.area.compareTo(b.area);
        case 4:
          cmp = a.status.index.compareTo(b.status.index);
        case 5:
          cmp = _repName(a.repId).compareTo(_repName(b.repId));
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
          title: 'Retailers',
          recordCount: ref.watch(demoRetailersProvider).length,
          filteredCount: filtered.length,
          searchHint: 'Search by shop, owner, area...',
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
                      Text('No retailers found',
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
                            label: const Text('Shop Name'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Owner'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Phone'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Area'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Status'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Assigned Rep'),
                            onSort: _onSort),
                      ],
                      rows: pageItems.map((retailer) {
                        return DataRow(
                          onSelectChanged: (_) {
                            context.go('/portal/retailers/${retailer.id}');
                          },
                          cells: [
                            DataCell(Text(
                              retailer.shopName,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            )),
                            DataCell(Text(retailer.ownerName)),
                            DataCell(Text(retailer.phone)),
                            DataCell(Text(retailer.area)),
                            DataCell(
                                _retailerStatusBadge(retailer.status)),
                            DataCell(Text(_repName(retailer.repId))),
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

  void _exportCsv(List<Retailer> retailers) {
    CsvExport.download(
      fileName: 'retailers.csv',
      headers: ['Shop Name', 'Owner', 'Phone', 'Area', 'Status', 'Assigned Rep'],
      rows: retailers.map((r) => [
        r.shopName,
        r.ownerName,
        r.phone,
        r.area,
        r.status.name,
        _repName(r.repId),
      ]).toList(),
    );
  }
}

Widget _retailerStatusBadge(RetailerStatus status) {
  final (color, label) = switch (status) {
    RetailerStatus.active => (Colors.green, 'Active'),
    RetailerStatus.pending => (Colors.orange, 'Pending'),
    RetailerStatus.inactive => (Colors.grey, 'Inactive'),
  };
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Text(label,
        style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w600, color: color)),
  );
}
