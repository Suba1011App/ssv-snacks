import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SnowFormField {
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool readOnly;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final String? hintText;
  final List<String>? dropdownItems;

  const SnowFormField({
    required this.label,
    required this.controller,
    this.validator,
    this.keyboardType,
    this.readOnly = false,
    this.inputFormatters,
    this.maxLines = 1,
    this.hintText,
    this.dropdownItems,
  });
}

class SnowFormDialog extends StatefulWidget {
  final String title;
  final List<SnowFormField> fields;
  final VoidCallback? onSave;
  final String saveLabel;

  const SnowFormDialog({
    super.key,
    required this.title,
    required this.fields,
    this.onSave,
    this.saveLabel = 'Save',
  });

  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required List<SnowFormField> fields,
    VoidCallback? onSave,
    String saveLabel = 'Save',
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => SnowFormDialog(
        title: title,
        fields: fields,
        onSave: onSave,
        saveLabel: saveLabel,
      ),
    );
  }

  @override
  State<SnowFormDialog> createState() => _SnowFormDialogState();
}

class _SnowFormDialogState extends State<SnowFormDialog> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(widget.title,
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final field in widget.fields) ...[
                          if (field.dropdownItems != null)
                            DropdownButtonFormField<String>(
                              value: field.controller.text.isNotEmpty
                                  ? field.controller.text
                                  : null,
                              decoration: InputDecoration(
                                labelText: field.label,
                                border: const OutlineInputBorder(),
                                hintText: field.hintText,
                              ),
                              items: field.dropdownItems!
                                  .map((item) => DropdownMenuItem(
                                        value: item,
                                        child: Text(item),
                                      ))
                                  .toList(),
                              onChanged: field.readOnly
                                  ? null
                                  : (v) {
                                      if (v != null) field.controller.text = v;
                                    },
                              validator: field.validator,
                            )
                          else
                            TextFormField(
                              controller: field.controller,
                              readOnly: field.readOnly,
                              keyboardType: field.keyboardType,
                              maxLines: field.maxLines,
                              inputFormatters: field.inputFormatters,
                              decoration: InputDecoration(
                                labelText: field.label,
                                border: const OutlineInputBorder(),
                                hintText: field.hintText,
                              ),
                              validator: field.validator,
                            ),
                          const SizedBox(height: 16),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          widget.onSave?.call();
                          Navigator.pop(context, true);
                        }
                      },
                      child: Text(widget.saveLabel),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
