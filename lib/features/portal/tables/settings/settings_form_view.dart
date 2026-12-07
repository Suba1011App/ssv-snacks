import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/business_settings_model.dart';
import '../../../../shared/widgets/snow_form_view.dart';
import '../../../../app.dart' show firestoreServiceProvider;

class SettingsFormView extends ConsumerStatefulWidget {
  const SettingsFormView({super.key});

  @override
  ConsumerState<SettingsFormView> createState() => _SettingsFormViewState();
}

class _SettingsFormViewState extends ConsumerState<SettingsFormView> {
  late final TextEditingController _legalName;
  late final TextEditingController _address;
  late final TextEditingController _state;
  late final TextEditingController _invoicePrefix;
  late final TextEditingController _minOrderValue;

  @override
  void initState() {
    super.initState();
    final s = ref.read(demoSettingsProvider);
    _legalName = TextEditingController(text: s.legalName);
    _address = TextEditingController(text: s.address);
    _state = TextEditingController(text: s.state);
    _invoicePrefix = TextEditingController(text: s.invoicePrefix);
    _minOrderValue = TextEditingController(text: s.minOrderValue.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _legalName.dispose();
    _address.dispose();
    _state.dispose();
    _invoicePrefix.dispose();
    _minOrderValue.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final isFirebase = ref.read(isFirebaseModeProvider);
    final settings = BusinessSettings(
      legalName: _legalName.text.trim(),
      address: _address.text.trim(),
      state: _state.text.trim(),
      invoicePrefix: _invoicePrefix.text.trim(),
      minOrderValue: double.tryParse(_minOrderValue.text.trim()) ?? 0,
    );

    if (isFirebase) {
      await ref.read(firestoreServiceProvider).updateSettings(settings);
    } else {
      ref.read(demoSettingsStateProvider.notifier).update(
        legalName: settings.legalName,
        address: settings.address,
        stateName: settings.state,
        invoicePrefix: settings.invoicePrefix,
        minOrderValue: settings.minOrderValue,
      );
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SnowFormView(
      title: 'Business Settings',
      actions: [
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save, size: 18),
          label: const Text('Save'),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
        ),
      ],
      sections: [
        SnowFormSection(
          title: 'Business Information',
          fields: [
            SnowFormField(
              label: 'Legal Name',
              value: TextField(
                controller: _legalName,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            SnowFormField(
              label: 'Address',
              value: TextField(
                controller: _address,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            SnowFormField(
              label: 'State',
              value: TextField(
                controller: _state,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ),
        SnowFormSection(
          title: 'Invoice Settings',
          fields: [
            SnowFormField(
              label: 'Invoice Prefix',
              value: TextField(
                controller: _invoicePrefix,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            SnowFormField(
              label: 'Minimum Order Value (₹)',
              value: TextField(
                controller: _minOrderValue,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
