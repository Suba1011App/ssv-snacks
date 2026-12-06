import 'package:flutter/material.dart';

class SnowFormField {
  final String label;
  final Widget value;

  const SnowFormField({required this.label, required this.value});
}

class SnowFormSection {
  final String title;
  final List<SnowFormField> fields;
  final int columns;

  const SnowFormSection({
    required this.title,
    required this.fields,
    this.columns = 2,
  });
}

class SnowFormView extends StatelessWidget {
  final String title;
  final Widget? titleTrailing;
  final List<Widget> actions;
  final List<SnowFormSection> sections;
  final List<Widget> relatedLists;
  final VoidCallback? onBack;

  const SnowFormView({
    super.key,
    required this.title,
    this.titleTrailing,
    this.actions = const [],
    this.sections = const [],
    this.relatedLists = const [],
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Action bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                if (onBack != null)
                  IconButton(
                    icon: const Icon(Icons.arrow_back, size: 20),
                    onPressed: onBack,
                    tooltip: 'Back to list',
                    style: IconButton.styleFrom(
                      minimumSize: const Size(36, 36),
                    ),
                  ),
                if (onBack != null) const SizedBox(width: 8),
                Expanded(
                  child: Row(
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
                      if (titleTrailing != null) ...[
                        const SizedBox(width: 12),
                        titleTrailing!,
                      ],
                    ],
                  ),
                ),
                ...actions.map((a) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: a,
                    )),
              ],
            ),
          ),

          // Form sections
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < sections.length; i++) ...[
                  if (i > 0) const SizedBox(height: 24),
                  _SectionWidget(section: sections[i]),
                ],
                if (relatedLists.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  ...relatedLists,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionWidget extends StatelessWidget {
  final SnowFormSection section;

  const _SectionWidget({required this.section});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  section.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final useOneCol = section.columns == 1 ||
                    constraints.maxWidth < 500;
                if (useOneCol) {
                  return Column(
                    children: section.fields
                        .map((f) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _FieldWidget(field: f),
                            ))
                        .toList(),
                  );
                }
                return _TwoColumnLayout(fields: section.fields);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TwoColumnLayout extends StatelessWidget {
  final List<SnowFormField> fields;

  const _TwoColumnLayout({required this.fields});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (int i = 0; i < fields.length; i += 2) {
      final left = fields[i];
      final right = i + 1 < fields.length ? fields[i + 1] : null;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _FieldWidget(field: left)),
              const SizedBox(width: 24),
              Expanded(
                child: right != null
                    ? _FieldWidget(field: right)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _FieldWidget extends StatelessWidget {
  final SnowFormField field;

  const _FieldWidget({required this.field});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          field.label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: field.value,
        ),
      ],
    );
  }
}
