import 'package:flutter/material.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../shared/utils/gst_calculator.dart';
import '../../../../shared/widgets/snow_form_view.dart';

class SettingsFormView extends StatelessWidget {
  const SettingsFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = DemoData.settings;

    return SnowFormView(
      title: 'Business Settings',
      actions: [
        FilledButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Demo: Settings saved')),
            );
          },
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
              value: Text(settings.legalName,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            SnowFormField(
              label: 'Address',
              value: Text(settings.address),
            ),
            SnowFormField(
              label: 'State',
              value: Text(settings.state),
            ),
          ],
        ),
        SnowFormSection(
          title: 'Invoice Settings',
          fields: [
            SnowFormField(
              label: 'Invoice Prefix',
              value: Text(settings.invoicePrefix),
            ),
            SnowFormField(
              label: 'Minimum Order Value',
              value: Text(
                  GstCalculator.formatCurrency(settings.minOrderValue)),
            ),
          ],
        ),
      ],
    );
  }
}
