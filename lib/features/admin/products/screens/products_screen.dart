import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        leading: _menuButton(context),
        actions: [
          FilledButton.icon(
            onPressed: () => _showAddProduct(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Product'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('products')
            .where('active', isEqualTo: true)
            .orderBy('name')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No products yet'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data()! as Map<String, dynamic>;
              final variants =
                  (data['variants'] as List<dynamic>?)?.length ?? 0;

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      (data['name'] as String? ?? '?')[0].toUpperCase(),
                    ),
                  ),
                  title: Text(data['name'] as String? ?? ''),
                  subtitle: Text(
                    'HSN: ${data['hsn'] ?? '—'} · GST: ${data['gstRate'] ?? 0}% · $variants variant(s)',
                  ),
                  trailing: Switch(
                    value: data['active'] as bool? ?? true,
                    onChanged: (v) {
                      docs[i].reference.update({'active': v});
                    },
                  ),
                ),
              );
            },
          );
        },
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

  void _showAddProduct(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Product'),
        content: const Text('Product form will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
