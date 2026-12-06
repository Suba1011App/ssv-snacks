import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/approval_model.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class ApprovalListView extends ConsumerStatefulWidget {
  const ApprovalListView({super.key});

  @override
  ConsumerState<ApprovalListView> createState() => _ApprovalListViewState();
}

class _ApprovalListViewState extends ConsumerState<ApprovalListView> {
  String _search = '';
  int _sortColumnIndex = 4;
  bool _sortAscending = false;

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  String _userName(String uid) {
    return DemoData.allUsers.where((u) => u.uid == uid).firstOrNull?.name ?? uid;
  }

  String _ritmNumber(String ritmId, List ritms) {
    final ritm = ritms.where((r) => r.id == ritmId).firstOrNull;
    return ritm?.number ?? ritmId;
  }

  String _ritmCatalogItem(String ritmId, List ritms) {
    final ritm = ritms.where((r) => r.id == ritmId).firstOrNull;
    return ritm?.catalogItemName ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final approvals = ref.watch(demoApprovalsProvider);
    final ritms = ref.watch(demoRitmsProvider);

    var filtered = approvals;
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      filtered = filtered.where((a) =>
        _ritmNumber(a.ritmId, ritms).toLowerCase().contains(q) ||
        _ritmCatalogItem(a.ritmId, ritms).toLowerCase().contains(q) ||
        _userName(a.approver).toLowerCase().contains(q) ||
        a.state.label.toLowerCase().contains(q)
      ).toList();
    }
    filtered = List.of(filtered)..sort(_comparator(ritms));

    return Column(
      children: [
        SnowListHeader(
          title: 'Approvals',
          recordCount: approvals.length,
          filteredCount: filtered.length,
          searchHint: 'Search by RITM, item, approver...',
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
                  Text('No approvals found', style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ]))
              : SingleChildScrollView(child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    sortColumnIndex: _sortColumnIndex,
                    sortAscending: _sortAscending,
                    showCheckboxColumn: false,
                    headingRowColor: WidgetStatePropertyAll(theme.colorScheme.surfaceContainerLow),
                    columns: [
                      DataColumn(label: const Text('Requested Item'), onSort: _onSort),
                      DataColumn(label: const Text('Catalog Item'), onSort: _onSort),
                      DataColumn(label: const Text('Approver'), onSort: _onSort),
                      DataColumn(label: const Text('State'), onSort: _onSort),
                      DataColumn(label: const Text('Created'), onSort: _onSort),
                    ],
                    rows: filtered.map((appr) => DataRow(
                      onSelectChanged: (_) => context.go('/portal/approvals/${appr.id}'),
                      cells: [
                        DataCell(GestureDetector(
                          onTap: () => context.go('/portal/ritms/${appr.ritmId}'),
                          child: Text(_ritmNumber(appr.ritmId, ritms), style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500)),
                        )),
                        DataCell(Text(_ritmCatalogItem(appr.ritmId, ritms))),
                        DataCell(Text(_userName(appr.approver))),
                        DataCell(_approvalStateBadge(appr.state)),
                        DataCell(Text(_dateFmt.format(appr.createdAt), style: theme.textTheme.bodySmall)),
                      ],
                    )).toList(),
                  ),
                )),
        ),
      ],
    );
  }

  int Function(Approval, Approval) _comparator(List ritms) {
    return (a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0: cmp = _ritmNumber(a.ritmId, ritms).compareTo(_ritmNumber(b.ritmId, ritms));
        case 1: cmp = _ritmCatalogItem(a.ritmId, ritms).compareTo(_ritmCatalogItem(b.ritmId, ritms));
        case 2: cmp = _userName(a.approver).compareTo(_userName(b.approver));
        case 3: cmp = a.state.index.compareTo(b.state.index);
        case 4: cmp = a.createdAt.compareTo(b.createdAt);
        default: cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    };
  }

  void _onSort(int columnIndex, bool ascending) {
    setState(() { _sortColumnIndex = columnIndex; _sortAscending = ascending; });
  }

  void _exportCsv(List<Approval> approvals, List ritms) {
    CsvExport.download(
      fileName: 'approvals.csv',
      headers: ['Requested Item', 'Catalog Item', 'Approver', 'State', 'Comments', 'Created', 'Decided'],
      rows: approvals.map((a) => [
        _ritmNumber(a.ritmId, ritms),
        _ritmCatalogItem(a.ritmId, ritms),
        _userName(a.approver),
        a.state.label,
        a.comments ?? '',
        _dateFmt.format(a.createdAt),
        a.decidedAt != null ? _dateFmt.format(a.decidedAt!) : '',
      ]).toList(),
    );
  }
}

Widget _approvalStateBadge(ApprovalState state) {
  final (color, label) = switch (state) {
    ApprovalState.requested => (Colors.orange, 'Requested'),
    ApprovalState.approved => (Colors.green, 'Approved'),
    ApprovalState.rejected => (Colors.red, 'Rejected'),
  };
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
    child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
  );
}
