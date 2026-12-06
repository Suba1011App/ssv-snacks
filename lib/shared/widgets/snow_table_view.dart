import 'package:flutter/material.dart';
import '../utils/csv_export.dart';

class SnowColumn<T> {
  final String label;
  final Widget Function(T item) cellBuilder;
  final Comparable Function(T item)? sortKey;
  final String Function(T item)? textValue;
  final bool numeric;

  const SnowColumn({
    required this.label,
    required this.cellBuilder,
    this.sortKey,
    this.textValue,
    this.numeric = false,
  });
}

class SnowTableView<T> extends StatefulWidget {
  final String title;
  final List<SnowColumn<T>> columns;
  final List<T> items;
  final String Function(T) searchableText;
  final void Function(T)? onRowTap;
  final String emptyMessage;
  final Widget? floatingAction;
  final Widget? leading;

  const SnowTableView({
    super.key,
    required this.title,
    required this.columns,
    required this.items,
    required this.searchableText,
    this.onRowTap,
    this.emptyMessage = 'No records found',
    this.floatingAction,
    this.leading,
  });

  @override
  State<SnowTableView<T>> createState() => _SnowTableViewState<T>();
}

class _SnowTableViewState<T> extends State<SnowTableView<T>> {
  String _search = '';
  int? _sortColumnIndex;
  bool _sortAscending = true;

  List<T> get _filtered {
    var list = widget.items;
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list
          .where((item) =>
              widget.searchableText(item).toLowerCase().contains(q))
          .toList();
    }
    if (_sortColumnIndex != null) {
      final col = widget.columns[_sortColumnIndex!];
      if (col.sortKey != null) {
        list = List.of(list)
          ..sort((a, b) {
            final cmp = col.sortKey!(a).compareTo(col.sortKey!(b));
            return _sortAscending ? cmp : -cmp;
          });
      }
    }
    return list;
  }

  bool get _canExport =>
      widget.columns.any((col) => col.textValue != null);

  void _exportCsv() {
    final filtered = _filtered;
    final exportCols = widget.columns.where((c) => c.textValue != null).toList();
    final headers = exportCols.map((c) => c.label).toList();
    final rows = filtered
        .map((item) => exportCols.map((c) => c.textValue!(item)).toList())
        .toList();
    CsvExport.download(
      fileName: '${widget.title.toLowerCase().replaceAll(' ', '_')}.csv',
      headers: headers,
      rows: rows,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: widget.leading,
        actions: [
          if (_canExport)
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Export to Excel (CSV)',
              onPressed: _exportCsv,
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'Search ${widget.title.toLowerCase()}...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _search = ''),
                      )
                    : null,
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: filtered.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined,
                      size: 48, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text(widget.emptyMessage,
                      style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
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
                    for (int i = 0; i < widget.columns.length; i++)
                      DataColumn(
                        label: Text(widget.columns[i].label,
                            style: theme.textTheme.labelLarge
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        numeric: widget.columns[i].numeric,
                        onSort: widget.columns[i].sortKey != null
                            ? (colIndex, ascending) {
                                setState(() {
                                  _sortColumnIndex = colIndex;
                                  _sortAscending = ascending;
                                });
                              }
                            : null,
                      ),
                  ],
                  rows: filtered.map((item) {
                    return DataRow(
                      onSelectChanged: widget.onRowTap != null
                          ? (_) => widget.onRowTap!(item)
                          : null,
                      cells: widget.columns
                          .map((col) => DataCell(col.cellBuilder(item)))
                          .toList(),
                    );
                  }).toList(),
                ),
              ),
            ),
      floatingActionButton: widget.floatingAction,
    );
  }
}
