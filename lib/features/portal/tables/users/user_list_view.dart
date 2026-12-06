import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../shared/models/user_model.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class UserListView extends StatefulWidget {
  const UserListView({super.key});

  @override
  State<UserListView> createState() => _UserListViewState();
}

class _UserListViewState extends State<UserListView> {
  String _search = '';
  int _sortColumnIndex = 0;
  bool _sortAscending = true;
  int _page = 0;
  int _rowsPerPage = 20;

  List<AppUser> get _filtered {
    var list = DemoData.allUsers;
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((u) =>
        u.name.toLowerCase().contains(q) ||
        u.phone.toLowerCase().contains(q) ||
        u.role.name.toLowerCase().contains(q)
      ).toList();
    }
    list = List.of(list)..sort(_comparator);
    return list;
  }

  int Function(AppUser, AppUser) get _comparator {
    return (a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0: cmp = a.name.compareTo(b.name);
        case 1: cmp = a.phone.compareTo(b.phone);
        case 2: cmp = a.role.name.compareTo(b.role.name);
        case 3: cmp = (a.active ? 1 : 0).compareTo(b.active ? 1 : 0);
        case 4:
          final aCount = DemoData.userGroupMembers.where((m) => m.userId == a.uid).length;
          final bCount = DemoData.userGroupMembers.where((m) => m.userId == b.uid).length;
          cmp = aCount.compareTo(bCount);
        default: cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filtered;
    final totalPages = (filtered.length / _rowsPerPage).ceil();
    final pageItems = filtered.skip(_page * _rowsPerPage).take(_rowsPerPage).toList();
    final startRecord = filtered.isEmpty ? 0 : _page * _rowsPerPage + 1;
    final endRecord = _page * _rowsPerPage + pageItems.length;

    return Column(
      children: [
        SnowListHeader(
          title: 'Users',
          recordCount: DemoData.allUsers.length,
          filteredCount: filtered.length,
          searchHint: 'Search by name, phone, role...',
          searchText: _search,
          onSearchChanged: (v) => setState(() { _search = v; _page = 0; }),
          onClearSearch: () => setState(() { _search = ''; _page = 0; }),
          onExportPressed: () => _exportCsv(_filtered),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.inbox_outlined, size: 48, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text('No users found', style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ]))
              : SingleChildScrollView(child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    sortColumnIndex: _sortColumnIndex,
                    sortAscending: _sortAscending,
                    showCheckboxColumn: false,
                    headingRowColor: WidgetStatePropertyAll(theme.colorScheme.surfaceContainerLow),
                    columns: [
                      DataColumn(label: const Text('Name'), onSort: _onSort),
                      DataColumn(label: const Text('Phone'), onSort: _onSort),
                      DataColumn(label: const Text('Role'), onSort: _onSort),
                      DataColumn(label: const Text('Active'), onSort: _onSort),
                      DataColumn(label: const Text('Groups'), numeric: true, onSort: _onSort),
                    ],
                    rows: pageItems.map((user) {
                      final groupCount = DemoData.userGroupMembers.where((m) => m.userId == user.uid).length;
                      return DataRow(
                        onSelectChanged: (_) => context.go('/portal/users/${user.uid}'),
                        cells: [
                          DataCell(Text(user.name, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500))),
                          DataCell(Text(user.phone)),
                          DataCell(Text(user.role.name[0].toUpperCase() + user.role.name.substring(1))),
                          DataCell(Text(user.active ? 'Yes' : 'No')),
                          DataCell(Text('$groupCount')),
                        ],
                      );
                    }).toList(),
                  ),
                )),
        ),
        if (filtered.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(color: theme.colorScheme.surface, border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant))),
            child: Row(children: [
              Text('$startRecord–$endRecord of ${filtered.length}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(width: 16),
              Text('Rows per page:', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(width: 8),
              DropdownButton<int>(value: _rowsPerPage, underline: const SizedBox.shrink(), isDense: true,
                items: const [DropdownMenuItem(value: 10, child: Text('10')), DropdownMenuItem(value: 20, child: Text('20')), DropdownMenuItem(value: 50, child: Text('50'))],
                onChanged: (v) { if (v != null) setState(() { _rowsPerPage = v; _page = 0; }); }),
              const Spacer(),
              IconButton(icon: const Icon(Icons.first_page, size: 20), onPressed: _page > 0 ? () => setState(() => _page = 0) : null),
              IconButton(icon: const Icon(Icons.chevron_left, size: 20), onPressed: _page > 0 ? () => setState(() => _page--) : null),
              Text('Page ${_page + 1} of ${totalPages.clamp(1, 999)}', style: theme.textTheme.bodySmall),
              IconButton(icon: const Icon(Icons.chevron_right, size: 20), onPressed: _page < totalPages - 1 ? () => setState(() => _page++) : null),
              IconButton(icon: const Icon(Icons.last_page, size: 20), onPressed: _page < totalPages - 1 ? () => setState(() => _page = totalPages - 1) : null),
            ]),
          ),
      ],
    );
  }

  void _onSort(int columnIndex, bool ascending) {
    setState(() { _sortColumnIndex = columnIndex; _sortAscending = ascending; });
  }

  void _exportCsv(List<AppUser> users) {
    CsvExport.download(
      fileName: 'users.csv',
      headers: ['Name', 'Phone', 'Role', 'Active', 'Groups'],
      rows: users.map((u) {
        final groupCount = DemoData.userGroupMembers.where((m) => m.userId == u.uid).length;
        return [
          u.name,
          u.phone,
          u.role.name,
          u.active ? 'Yes' : 'No',
          '$groupCount',
        ];
      }).toList(),
    );
  }
}
