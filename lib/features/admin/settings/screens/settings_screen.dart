import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _legalName = TextEditingController();
  final _gstin = TextEditingController();
  final _address = TextEditingController();
  final _state = TextEditingController();
  final _invoicePrefix = TextEditingController();
  final _minOrder = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final doc = await FirebaseFirestore.instance
        .collection('settings')
        .doc('business')
        .get();
    if (doc.exists) {
      final d = doc.data()!;
      _legalName.text = d['legalName'] as String? ?? '';
      _gstin.text = d['gstin'] as String? ?? '';
      _address.text = d['address'] as String? ?? '';
      _state.text = d['state'] as String? ?? '';
      _invoicePrefix.text = d['invoicePrefix'] as String? ?? '';
      _minOrder.text = '${d['minOrderValue'] ?? 0}';
    }
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    await FirebaseFirestore.instance
        .collection('settings')
        .doc('business')
        .set({
      'legalName': _legalName.text.trim(),
      'gstin': _gstin.text.trim(),
      'address': _address.text.trim(),
      'state': _state.text.trim(),
      'invoicePrefix': _invoicePrefix.text.trim(),
      'minOrderValue': int.tryParse(_minOrder.text.trim()) ?? 0,
    }, SetOptions(merge: true));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved')),
      );
    }
  }

  @override
  void dispose() {
    _legalName.dispose();
    _gstin.dispose();
    _address.dispose();
    _state.dispose();
    _invoicePrefix.dispose();
    _minOrder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: _menuButton(context),
        actions: [
          FilledButton(onPressed: _save, child: const Text('Save')),
          const SizedBox(width: 12),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _legalName,
                        decoration:
                            const InputDecoration(labelText: 'Legal Name'),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _gstin,
                        decoration: const InputDecoration(labelText: 'GSTIN'),
                        maxLength: 15,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _address,
                        decoration:
                            const InputDecoration(labelText: 'Address'),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _state,
                        decoration: const InputDecoration(labelText: 'State'),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _invoicePrefix,
                        decoration: const InputDecoration(
                            labelText: 'Invoice Prefix (e.g. SW)'),
                        maxLength: 4,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _minOrder,
                        decoration: const InputDecoration(
                          labelText: 'Minimum Order Value (₹)',
                          helperText: '0 to disable',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget? _menuButton(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= 800) return null;
    return IconButton(
      icon: const Icon(Icons.menu),
      onPressed: () => Scaffold.of(context).openDrawer(),
    );
  }
}
