import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/notification_model.dart';
import '../../shared/models/registration_request_model.dart';
import '../../core/demo/demo_providers.dart';
import '../../core/demo/demo_data.dart';

class RegistrationFormPage extends ConsumerStatefulWidget {
  const RegistrationFormPage({super.key});

  @override
  ConsumerState<RegistrationFormPage> createState() => _RegistrationFormPageState();
}

class _RegistrationFormPageState extends ConsumerState<RegistrationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _shopNameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _stateCtrl = TextEditingController(text: 'Tamil Nadu');
  final _gstinCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _shopNameCtrl.dispose();
    _addressCtrl.dispose();
    _areaCtrl.dispose();
    _stateCtrl.dispose();
    _gstinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('New User Registration')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Icon(Icons.person_add, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              'Register for SSV Snacks',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Your registration will be reviewed by the owner.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneCtrl,
              decoration: const InputDecoration(
                labelText: 'Phone Number *',
                prefixIcon: Icon(Icons.phone_outlined),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _shopNameCtrl,
              decoration: const InputDecoration(
                labelText: 'Shop Name *',
                prefixIcon: Icon(Icons.store_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressCtrl,
              decoration: const InputDecoration(
                labelText: 'Shop Address *',
                prefixIcon: Icon(Icons.location_on_outlined),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _areaCtrl,
              decoration: const InputDecoration(
                labelText: 'Area *',
                prefixIcon: Icon(Icons.map_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _stateCtrl,
              decoration: const InputDecoration(
                labelText: 'State *',
                prefixIcon: Icon(Icons.flag_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _gstinCtrl,
              decoration: const InputDecoration(
                labelText: 'GSTIN (optional)',
                prefixIcon: Icon(Icons.receipt_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _submitRegistration,
              icon: const Icon(Icons.send),
              label: const Text('Submit Registration'),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  void _submitRegistration() {
    if (!_formKey.currentState!.validate()) return;

    final regId = 'reg_${DateTime.now().millisecondsSinceEpoch}';

    ref.read(demoRegistrationRequestsProvider.notifier).add(
      RegistrationRequest(
        id: regId,
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        shopName: _shopNameCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        area: _areaCtrl.text.trim(),
        state: _stateCtrl.text.trim(),
        gstin: _gstinCtrl.text.trim().isEmpty ? null : _gstinCtrl.text.trim(),
        createdAt: DateTime.now(),
      ),
    );

    ref.read(demoNotificationsProvider.notifier).add(
      AppNotification(
        id: 'notif_reg_$regId',
        userId: DemoData.ownerUser.uid,
        title: 'New Registration Request',
        body: 'A new user "${_shopNameCtrl.text.trim()}" has requested access to SSV Snacks.\n'
            'Name: ${_nameCtrl.text.trim()}\n'
            'Phone: ${_phoneCtrl.text.trim()}\n'
            'Shop: ${_shopNameCtrl.text.trim()}\n'
            'Area: ${_areaCtrl.text.trim()}',
        type: NotificationType.registrationRequest,
        createdAt: DateTime.now(),
        metadata: {'registrationId': regId},
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Registration submitted! Awaiting owner approval.')),
    );
    Navigator.pop(context);
  }
}
