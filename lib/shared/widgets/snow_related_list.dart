import 'package:flutter/material.dart';
import 'snow_table_view.dart';

class SnowRelatedList<T> extends StatelessWidget {
  final String title;
  final List<SnowColumn<T>> columns;
  final List<T> items;
  final void Function(T)? onRowTap;

  const SnowRelatedList({
    super.key,
    required this.title,
    required this.columns,
    required this.items,
    this.onRowTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outlineVariant,
                ),
              ),
            ),
            child: Row(
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${items.length}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No records',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                showCheckboxColumn: false,
                headingRowHeight: 40,
                dataRowMinHeight: 36,
                dataRowMaxHeight: 44,
                columnSpacing: 32,
                headingRowColor: WidgetStatePropertyAll(
                  theme.colorScheme.surfaceContainerLow.withValues(alpha: 0.5),
                ),
                columns: columns
                    .map((col) => DataColumn(
                          label: Text(
                            col.label,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          numeric: col.numeric,
                        ))
                    .toList(),
                rows: items
                    .map((item) => DataRow(
                          onSelectChanged: onRowTap != null
                              ? (_) => onRowTap!(item)
                              : null,
                          cells: columns
                              .map((col) => DataCell(col.cellBuilder(item)))
                              .toList(),
                        ))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}
