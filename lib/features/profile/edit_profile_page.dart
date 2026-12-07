import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/notification_model.dart';
import '../../shared/models/retailer_model.dart';
import '../../core/demo/demo_providers.dart';
import '../../core/demo/demo_data.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _shopNameCtrl;
  late TextEditingController _addressCtrl;

  Retailer? _retailer;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _shopNameCtrl = TextEditingController();
    _addressCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _shopNameCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  void _loadData() {
    final user = ref.read(demoCurrentUserProvider);
    _nameCtrl.text = user.name;
    _phoneCtrl.text = user.phone;

    if (user.retailerId != null) {
      final retailers = ref.read(demoRetailersProvider);
      _retailer = retailers.cast<Retailer?>().firstWhere(
        (r) => r!.id == user.retailerId,
        orElse: () => null,
      );
      if (_retailer != null) {
        _shopNameCtrl.text = _retailer!.shopName;
        _addressCtrl.text = _retailer!.address;
      }
    }
  }

  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(demoCurrentUserProvider);
    if (!_initialized) {
      _loadData();
      _initialized = true;
    }
    final theme = Theme.of(context);
    final isRetailer = user.role == UserRole.retailer;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                  style: theme.textTheme.headlineLarge?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Chip(
                avatar: Icon(_roleIcon(user.role), size: 18),
                label: Text(user.role.name.toUpperCase()),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneCtrl,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone_outlined),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Phone is required' : null,
            ),
            if (isRetailer) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _shopNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Shop Name',
                  prefixIcon: Icon(Icons.store_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Shop name is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressCtrl,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Address is required' : null,
              ),
            ],
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _saveProfile,
              icon: const Icon(Icons.save),
              label: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(demoCurrentUserProvider);
    final changes = <String, List<String>>{};

    if (_nameCtrl.text.trim() != user.name) {
      changes['Name'] = [user.name, _nameCtrl.text.trim()];
    }
    if (_phoneCtrl.text.trim() != user.phone) {
      changes['Phone'] = [user.phone, _phoneCtrl.text.trim()];
    }

    if (user.role == UserRole.retailer && _retailer != null) {
      if (_shopNameCtrl.text.trim() != _retailer!.shopName) {
        changes['Shop Name'] = [_retailer!.shopName, _shopNameCtrl.text.trim()];
      }
      if (_addressCtrl.text.trim() != _retailer!.address) {
        changes['Address'] = [_retailer!.address, _addressCtrl.text.trim()];
      }
    }

    if (changes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No changes to save.')),
      );
      return;
    }

    ref.read(demoAllUsersProvider.notifier).update(
      user.uid,
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
    );

    if (user.role == UserRole.retailer && _retailer != null) {
      ref.read(demoRetailersStateProvider.notifier).update(
        _retailer!.id,
        shopName: _shopNameCtrl.text.trim(),
        ownerName: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
      );
    }

    final changeSummary = changes.entries
        .map((e) => '${e.key}: ${e.value[0]} → ${e.value[1]}')
        .join('\n');

    final notifId = 'notif_profile_${DateTime.now().millisecondsSinceEpoch}';
    ref.read(demoNotificationsProvider.notifier).add(
      AppNotification(
        id: notifId,
        userId: DemoData.ownerUser.uid,
        title: 'Profile Updated – ${user.name}',
        body: '${user.name} has updated their profile.\n$changeSummary',
        type: NotificationType.profileChange,
        createdAt: DateTime.now(),
        metadata: {'changedBy': user.uid},
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully!')),
    );
    Navigator.pop(context);
  }

  IconData _roleIcon(UserRole role) => switch (role) {
    UserRole.owner => Icons.admin_panel_settings,
    UserRole.rep => Icons.support_agent,
    UserRole.retailer => Icons.shopping_bag,
  };
}
