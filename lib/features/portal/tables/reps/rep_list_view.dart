import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/rep_model.dart';
import '../../../../shared/utils/csv_export.dart';
import '../../../../shared/widgets/snow_list_header.dart';

class RepListView extends ConsumerStatefulWidget {
  const RepListView({super.key});

  @override
  ConsumerState<RepListView> createState() => _RepListViewState();
}

class _RepListViewState extends ConsumerState<RepListView> {
  String _search = '';
  int _sortColumnIndex = 0;
  bool _sortAscending = true;

  static final _dateFmt = DateFormat('dd MMM yyyy');

  int _retailerCount(String repId) {
    return ref.read(demoRetailersProvider).where((r) => r.repId == repId).length;
  }

  List<Rep> get _filtered {
    var list = ref.read(demoRepsProvider);
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((r) {
        return r.name.toLowerCase().contains(q) ||
            r.phone.toLowerCase().contains(q);
      }).toList();
    }
    list = List.of(list)..sort(_comparator);
    return list;
  }

  int Function(Rep, Rep) get _comparator {
    return (a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0:
          cmp = a.name.compareTo(b.name);
        case 1:
          cmp = a.phone.compareTo(b.phone);
        case 2:
          cmp = (a.active ? 1 : 0).compareTo(b.active ? 1 : 0);
        case 3:
          cmp = _retailerCount(a.id).compareTo(_retailerCount(b.id));
        case 4:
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

    return Column(
      children: [
        SnowListHeader(
          title: 'Sales Reps',
          recordCount: ref.watch(demoRepsProvider).length,
          filteredCount: filtered.length,
          searchHint: 'Search by name, phone...',
          searchText: _search,
          onSearchChanged: (v) => setState(() => _search = v),
          onClearSearch: () => setState(() => _search = ''),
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
                      Text('No reps found',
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
                            label: const Text('Name'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Phone'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Active'), onSort: _onSort),
                        DataColumn(
                            label: const Text('Retailers'),
                            numeric: true,
                            onSort: _onSort),
                        DataColumn(
                            label: const Text('Created'), onSort: _onSort),
                      ],
                      rows: filtered.map((rep) {
                        return DataRow(
                          onSelectChanged: (_) {
                            context.go('/portal/reps/${rep.id}');
                          },
                          cells: [
                            DataCell(Text(
                              rep.name,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            )),
                            DataCell(Text(rep.phone)),
                            DataCell(Text(rep.active ? 'Yes' : 'No')),
                            DataCell(Text('${_retailerCount(rep.id)}')),
                            DataCell(Text(_dateFmt.format(rep.createdAt))),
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

  void _exportCsv(List<Rep> reps) {
    CsvExport.download(
      fileName: 'sales_reps.csv',
      headers: ['Name', 'Phone', 'Active', 'Retailers', 'Created'],
      rows: reps.map((r) => [
        r.name,
        r.phone,
        r.active ? 'Yes' : 'No',
        '${_retailerCount(r.id)}',
        _dateFmt.format(r.createdAt),
      ]).toList(),
    );
  }
}
