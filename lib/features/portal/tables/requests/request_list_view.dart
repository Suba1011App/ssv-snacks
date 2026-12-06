import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/request_model.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class RequestListView extends ConsumerStatefulWidget {
  const RequestListView({super.key});

  @override
  ConsumerState<RequestListView> createState() => _RequestListViewState();
}

class _RequestListViewState extends ConsumerState<RequestListView> {
  String _search = '';
  int _sortColumnIndex = 4;
  bool _sortAscending = false;

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  String _userName(String uid) {
    return DemoData.allUsers.where((u) => u.uid == uid).firstOrNull?.name ?? uid;
  }

  int _ritmCount(String reqId, List<RequestedItem> ritms) {
    return ritms.where((r) => r.requestId == reqId).length;
  }

  List<ServiceRequest> _filter(List<ServiceRequest> requests) {
    var list = requests;
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((r) =>
        r.number.toLowerCase().contains(q) ||
        r.description.toLowerCase().contains(q) ||
        _userName(r.requestedBy).toLowerCase().contains(q)
      ).toList();
    }
    return List.of(list)..sort(_comparator);
  }

  int Function(ServiceRequest, ServiceRequest) get _comparator {
    return (a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0: cmp = a.number.compareTo(b.number);
        case 1: cmp = _userName(a.requestedBy).compareTo(_userName(b.requestedBy));
        case 2: cmp = a.description.compareTo(b.description);
        case 3: cmp = a.state.index.compareTo(b.state.index);
        case 4: cmp = a.openedAt.compareTo(b.openedAt);
        default: cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final requests = ref.watch(demoRequestsProvider);
    final ritms = ref.watch(demoRitmsProvider);
    final filtered = _filter(requests);

    return Column(
      children: [
        SnowListHeader(
          title: 'Requests',
          recordCount: requests.length,
          filteredCount: filtered.length,
          searchHint: 'Search by number, description...',
          searchText: _search,
          onSearchChanged: (v) => setState(() => _search = v),
          onClearSearch: () => setState(() => _search = ''),
          onExportPressed: () => _exportCsv(filtered, ritms),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.inbox_outlined, size: 48, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text('No requests found', style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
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
                      DataColumn(label: const Text('Requested By'), onSort: _onSort),
                      DataColumn(label: const Text('Description'), onSort: _onSort),
                      DataColumn(label: const Text('State'), onSort: _onSort),
                      DataColumn(label: const Text('Opened'), onSort: _onSort),
                      const DataColumn(label: Text('Items'), numeric: true),
                    ],
                    rows: filtered.map((req) => DataRow(
                      onSelectChanged: (_) => context.go('/portal/requests/${req.id}'),
                      cells: [
                        DataCell(Text(req.number, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500))),
                        DataCell(Text(_userName(req.requestedBy))),
                        DataCell(ConstrainedBox(constraints: const BoxConstraints(maxWidth: 300), child: Text(req.description, overflow: TextOverflow.ellipsis))),
                        DataCell(_stateBadge(req.state)),
                        DataCell(Text(_dateFmt.format(req.openedAt), style: theme.textTheme.bodySmall)),
                        DataCell(Text('${_ritmCount(req.id, ritms)}')),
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

  void _exportCsv(List<ServiceRequest> requests, List<RequestedItem> ritms) {
    CsvExport.download(
      fileName: 'requests.csv',
      headers: ['Number', 'Requested By', 'Description', 'State', 'Opened', 'Items'],
      rows: requests.map((r) => [
        r.number,
        _userName(r.requestedBy),
        r.description,
        r.state.label,
        _dateFmt.format(r.openedAt),
        '${_ritmCount(r.id, ritms)}',
      ]).toList(),
    );
  }
}

Widget _stateBadge(RequestState state) {
  final (color, label) = switch (state) {
    RequestState.open => (Colors.blue, 'Open'),
    RequestState.approved => (Colors.green, 'Approved'),
    RequestState.closed => (Colors.grey, 'Closed'),
    RequestState.cancelled => (Colors.red, 'Cancelled'),
  };
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
    child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
  );
}
