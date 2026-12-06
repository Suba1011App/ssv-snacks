import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/request_model.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class RitmListView extends ConsumerStatefulWidget {
  const RitmListView({super.key});

  @override
  ConsumerState<RitmListView> createState() => _RitmListViewState();
}

class _RitmListViewState extends ConsumerState<RitmListView> {
  String _search = '';
  int _sortColumnIndex = 5;
  bool _sortAscending = false;

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  String _groupName(String groupId) {
    return DemoData.groups.where((g) => g.id == groupId).firstOrNull?.name ?? groupId;
  }

  String _reqNumber(String reqId, List<ServiceRequest> reqs) {
    return reqs.where((r) => r.id == reqId).firstOrNull?.number ?? reqId;
  }

  List<RequestedItem> _filter(List<RequestedItem> ritms, List<ServiceRequest> reqs) {
    var list = ritms;
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((r) =>
        r.number.toLowerCase().contains(q) ||
        r.catalogItemName.toLowerCase().contains(q) ||
        _groupName(r.assignmentGroup).toLowerCase().contains(q)
      ).toList();
    }
    return List.of(list)..sort(_comparator(reqs));
  }

  int Function(RequestedItem, RequestedItem) _comparator(List<ServiceRequest> reqs) {
    return (a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0: cmp = a.number.compareTo(b.number);
        case 1: cmp = _reqNumber(a.requestId, reqs).compareTo(_reqNumber(b.requestId, reqs));
        case 2: cmp = a.catalogItemName.compareTo(b.catalogItemName);
        case 3: cmp = a.state.index.compareTo(b.state.index);
        case 4: cmp = _groupName(a.assignmentGroup).compareTo(_groupName(b.assignmentGroup));
        case 5: cmp = a.openedAt.compareTo(b.openedAt);
        default: cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ritms = ref.watch(demoRitmsProvider);
    final reqs = ref.watch(demoRequestsProvider);
    final filtered = _filter(ritms, reqs);

    return Column(
      children: [
        SnowListHeader(
          title: 'Requested Items',
          recordCount: ritms.length,
          filteredCount: filtered.length,
          searchHint: 'Search by number, catalog item...',
          searchText: _search,
          onSearchChanged: (v) => setState(() => _search = v),
          onClearSearch: () => setState(() => _search = ''),
          onExportPressed: () => _exportCsv(filtered, reqs),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.inbox_outlined, size: 48, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text('No requested items found', style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ]))
              : SingleChildScrollView(child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    sortColumnIndex: _sortColumnIndex,
                    sortAscending: _sortAscending,
                    showCheckboxColumn: false,
                    headingRowColor: WidgetStatePropertyAll(theme.colorScheme.surfaceContainerLow),
                    columns: [
                      DataColumn(label: const Text('Number'), onSort: _onSort),
                      DataColumn(label: const Text('Request'), onSort: _onSort),
                      DataColumn(label: const Text('Catalog Item'), onSort: _onSort),
                      DataColumn(label: const Text('State'), onSort: _onSort),
                      DataColumn(label: const Text('Assignment Group'), onSort: _onSort),
                      DataColumn(label: const Text('Opened'), onSort: _onSort),
                    ],
                    rows: filtered.map((ritm) => DataRow(
                      onSelectChanged: (_) => context.go('/portal/ritms/${ritm.id}'),
                      cells: [
                        DataCell(Text(ritm.number, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500))),
                        DataCell(GestureDetector(
                          onTap: () => context.go('/portal/requests/${ritm.requestId}'),
                          child: Text(_reqNumber(ritm.requestId, reqs), style: TextStyle(color: theme.colorScheme.primary, decoration: TextDecoration.underline)),
                        )),
                        DataCell(Text(ritm.catalogItemName)),
                        DataCell(_ritmStateBadge(ritm.state)),
                        DataCell(Text(_groupName(ritm.assignmentGroup))),
                        DataCell(Text(_dateFmt.format(ritm.openedAt), style: theme.textTheme.bodySmall)),
                      ],
                    )).toList(),
                  ),
                )),
        ),
      ],
    );
  }

  void _onSort(int columnIndex, bool ascending) {
    setState(() { _sortColumnIndex = columnIndex; _sortAscending = ascending; });
  }

  void _exportCsv(List<RequestedItem> ritms, List<ServiceRequest> reqs) {
    CsvExport.download(
      fileName: 'requested_items.csv',
      headers: ['Number', 'Request', 'Catalog Item', 'State', 'Assignment Group', 'Opened'],
      rows: ritms.map((r) => [
        r.number,
        _reqNumber(r.requestId, reqs),
        r.catalogItemName,
        r.state.label,
        _groupName(r.assignmentGroup),
        _dateFmt.format(r.openedAt),
      ]).toList(),
    );
  }
}

Widget _ritmStateBadge(RitmState state) {
  final color = switch (state) {
    RitmState.open => Colors.blue,
    RitmState.approved => Colors.teal,
    RitmState.workInProgress => Colors.orange,
    RitmState.closedComplete => Colors.green,
    RitmState.closedIncomplete => Colors.red,
    RitmState.cancelled => Colors.grey,
  };
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
    child: Text(state.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
  );
}
