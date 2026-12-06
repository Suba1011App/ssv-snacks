import 'package:flutter/material.dart';
import 'status_badge.dart';

class SnowField {
  final String label;
  final String value;
  final Widget? customWidget;

  const SnowField({
    required this.label,
    this.value = '',
    this.customWidget,
  });
}

class SnowSection {
  final String title;
  final List<SnowField> fields;

  const SnowSection({
    required this.title,
    required this.fields,
  });
}

class SnowDetailView extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? status;
  final List<SnowSection> sections;
  final List<Widget>? actions;

  const SnowDetailView({
    super.key,
    required this.title,
    this.subtitle,
    this.status,
    required this.sections,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (status != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: StatusBadge(status: status!),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(subtitle!,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ),
          for (final section in sections) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(section.title,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    for (final field in section.fields)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 140,
                              child: Text(field.label,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme
                                          .colorScheme.onSurfaceVariant)),
                            ),
                            Expanded(
                              child: field.customWidget ??
                                  Text(field.value,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                              fontWeight: FontWeight.w500)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (actions != null && actions!.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...actions!.map((action) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: action,
                )),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
