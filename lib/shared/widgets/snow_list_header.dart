import 'package:flutter/material.dart';

class SnowListHeader extends StatelessWidget {
  final String title;
  final int recordCount;
  final int filteredCount;
  final String searchHint;
  final ValueChanged<String> onSearchChanged;
  final String searchText;
  final VoidCallback? onClearSearch;
  final VoidCallback? onNewPressed;
  final String newLabel;
  final VoidCallback? onExportPressed;

  const SnowListHeader({
    super.key,
    required this.title,
    required this.recordCount,
    this.filteredCount = -1,
    this.searchHint = 'Search...',
    required this.onSearchChanged,
    this.searchText = '',
    this.onClearSearch,
    this.onNewPressed,
    this.newLabel = 'New',
    this.onExportPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showFiltered = filteredCount >= 0 && filteredCount != recordCount;
    final countText =
        showFiltered ? '$filteredCount of $recordCount' : '$recordCount';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;

        final titleRow = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$countText records',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        );

        final searchField = SizedBox(
          width: isCompact ? double.infinity : 260,
          height: 36,
          child: TextField(
            onChanged: onSearchChanged,
            style: theme.textTheme.bodySmall,
            decoration: InputDecoration(
              hintText: searchHint,
              hintStyle: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              prefixIcon: const Icon(Icons.search, size: 18),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 36,
              ),
              suffixIcon: searchText.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 16),
                      onPressed: onClearSearch,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    )
                  : null,
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerHighest,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(
                  color: theme.colorScheme.outlineVariant,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        );

        final exportButton = onExportPressed != null
            ? OutlinedButton.icon(
                onPressed: onExportPressed,
                icon: const Icon(Icons.download, size: 18),
                label: const Text('Export'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  textStyle: theme.textTheme.labelMedium,
                ),
              )
            : null;

        final newButton = onNewPressed != null
            ? FilledButton.icon(
                onPressed: onNewPressed,
                icon: const Icon(Icons.add, size: 18),
                label: Text(newLabel),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  textStyle: theme.textTheme.labelMedium,
                ),
              )
            : null;

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 12 : 20,
            vertical: isCompact ? 8 : 12,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: titleRow),
                        if (exportButton != null) ...[
                          const SizedBox(width: 8),
                          exportButton,
                        ],
                        if (newButton != null) ...[
                          const SizedBox(width: 8),
                          newButton,
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    searchField,
                  ],
                )
              : Row(
                  children: [
                    titleRow,
                    const Spacer(),
                    searchField,
                    if (exportButton != null) ...[
                      const SizedBox(width: 12),
                      exportButton,
                    ],
                    if (newButton != null) ...[
                      const SizedBox(width: 12),
                      newButton,
                    ],
                  ],
                ),
        );
      },
    );
  }
}
