import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RepsScreen extends StatelessWidget {
  const RepsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Reps'),
        leading: _menuButton(context),
        actions: [
          FilledButton.icon(
            onPressed: () => _showAddRep(context),
            icon: const Icon(Icons.person_add),
            label: const Text('Add Rep'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reps')
            .orderBy('name')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No sales reps'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data()! as Map<String, dynamic>;

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      (data['name'] as String? ?? '?')[0].toUpperCase(),
                    ),
                  ),
                  title: Text(data['name'] as String? ?? ''),
                  subtitle: Text(data['phone'] as String? ?? ''),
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

  void _showAddRep(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Sales Rep'),
        content: const Text('Rep form will be implemented here.'),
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
