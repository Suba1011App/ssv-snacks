import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/request_model.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class SctaskListView extends ConsumerStatefulWidget {
  const SctaskListView({super.key});

  @override
  ConsumerState<SctaskListView> createState() => _SctaskListViewState();
}

class _SctaskListViewState extends ConsumerState<SctaskListView> {
  String _search = '';
  int _sortColumnIndex = 6;
  bool _sortAscending = false;

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  String _userName(String? uid) {
    if (uid == null) return 'Unassigned';
    return DemoData.allUsers.where((u) => u.uid == uid).firstOrNull?.name ?? uid;
  }

  String _groupName(String groupId) {
    return DemoData.groups.where((g) => g.id == groupId).firstOrNull?.name ?? groupId;
  }

  String _ritmNumber(String ritmId, List<RequestedItem> ritms) {
    return ritms.where((r) => r.id == ritmId).firstOrNull?.number ?? ritmId;
  }

  List<SCTask> _filter(List<SCTask> tasks, List<RequestedItem> ritms) {
    var list = tasks;
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((t) =>
        t.number.toLowerCase().contains(q) ||
        t.shortDescription.toLowerCase().contains(q) ||
        _groupName(t.assignmentGroup).toLowerCase().contains(q)
      ).toList();
    }
    return List.of(list)..sort(_comparator(ritms));
  }

  int Function(SCTask, SCTask) _comparator(List<RequestedItem> ritms) {
    return (a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0: cmp = a.number.compareTo(b.number);
        case 1: cmp = _ritmNumber(a.ritmId, ritms).compareTo(_ritmNumber(b.ritmId, ritms));
        case 2: cmp = a.shortDescription.compareTo(b.shortDescription);
        case 3: cmp = a.state.index.compareTo(b.state.index);
        case 4: cmp = _groupName(a.assignmentGroup).compareTo(_groupName(b.assignmentGroup));
        case 5: cmp = _userName(a.assignedTo).compareTo(_userName(b.assignedTo));
        case 6: cmp = a.openedAt.compareTo(b.openedAt);
        default: cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tasks = ref.watch(demoSctasksProvider);
    final ritms = ref.watch(demoRitmsProvider);
    final filtered = _filter(tasks, ritms);

    return Column(
      children: [
        SnowListHeader(
          title: 'Catalog Tasks',
          recordCount: tasks.length,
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
                  Text('No tasks found', style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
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
                      DataColumn(label: const Text('Requested Item'), onSort: _onSort),
                      DataColumn(label: const Text('Description'), onSort: _onSort),
                      DataColumn(label: const Text('State'), onSort: _onSort),
                      DataColumn(label: const Text('Assignment Group'), onSort: _onSort),
                      DataColumn(label: const Text('Assigned To'), onSort: _onSort),
                      DataColumn(label: const Text('Opened'), onSort: _onSort),
                    ],
                    rows: filtered.map((task) => DataRow(
                      onSelectChanged: (_) => context.go('/portal/sctasks/${task.id}'),
                      cells: [
                        DataCell(Text(task.number, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500))),
                        DataCell(GestureDetector(
                          onTap: () => context.go('/portal/ritms/${task.ritmId}'),
                          child: Text(_ritmNumber(task.ritmId, ritms), style: TextStyle(color: theme.colorScheme.primary, decoration: TextDecoration.underline)),
                        )),
                        DataCell(ConstrainedBox(constraints: const BoxConstraints(maxWidth: 300), child: Text(task.shortDescription, overflow: TextOverflow.ellipsis))),
                        DataCell(_taskStateBadge(task.state)),
                        DataCell(Text(_groupName(task.assignmentGroup))),
                        DataCell(_AssignedToDropdown(task: task, ref: ref)),
                        DataCell(Text(_dateFmt.format(task.openedAt), style: theme.textTheme.bodySmall)),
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

  void _exportCsv(List<SCTask> tasks, List<RequestedItem> ritms) {
    CsvExport.download(
      fileName: 'catalog_tasks.csv',
      headers: ['Number', 'Requested Item', 'Description', 'State', 'Assignment Group', 'Assigned To', 'Opened'],
      rows: tasks.map((t) => [
        t.number,
        _ritmNumber(t.ritmId, ritms),
        t.shortDescription,
        t.state.label,
        _groupName(t.assignmentGroup),
        _userName(t.assignedTo),
        _dateFmt.format(t.openedAt),
      ]).toList(),
    );
  }
}

class _AssignedToDropdown extends StatelessWidget {
  final SCTask task;
  final WidgetRef ref;
  const _AssignedToDropdown({required this.task, required this.ref});

  @override
  Widget build(BuildContext context) {
    final allUsers = DemoData.allUsers;
    final reps = allUsers.where((u) => u.role.name == 'rep' || u.role.name == 'owner').toList();
    final currentName = task.assignedTo != null
        ? allUsers.where((u) => u.uid == task.assignedTo).firstOrNull?.name ?? 'Unassigned'
        : 'Unassigned';

    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: Text('Assign ${task.number} to'),
            children: [
              SimpleDialogOption(
                onPressed: () {
                  ref.read(demoSctasksProvider.notifier).update(task.id, assignedTo: '');
                  Navigator.pop(ctx);
                },
                child: const Text('Unassigned'),
              ),
              for (final user in reps)
                SimpleDialogOption(
                  onPressed: () {
                    ref.read(demoSctasksProvider.notifier).update(task.id, assignedTo: user.uid);
                    Navigator.pop(ctx);
                  },
                  child: Text('${user.name} (${user.role.name})'),
                ),
            ],
          ),
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(currentName),
          const SizedBox(width: 4),
          Icon(Icons.edit, size: 14, color: Theme.of(context).colorScheme.primary),
        ],
      ),
    );
  }
}

Widget _taskStateBadge(SCTaskState state) {
  final color = switch (state) {
    SCTaskState.open => Colors.blue,
    SCTaskState.workInProgress => Colors.orange,
    SCTaskState.closedComplete => Colors.green,
    SCTaskState.closedIncomplete => Colors.red,
    SCTaskState.cancelled => Colors.grey,
  };
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
    child: Text(state.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
  );
}
