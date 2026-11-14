import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock'),
        leading: _menuButton(context),
        actions: [
          FilledButton.icon(
            onPressed: () => _showStockIn(context),
            icon: const Icon(Icons.add),
            label: const Text('Stock In'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance.collection('stock').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No stock records'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data()! as Map<String, dynamic>;
              final onHand = (data['onHand'] as num?)?.toInt() ?? 0;
              final reserved = (data['reserved'] as num?)?.toInt() ?? 0;
              final available = onHand - reserved;
              final lowLevel =
                  (data['lowStockLevel'] as num?)?.toInt() ?? 0;

              final statusColor = available <= 0
                  ? Colors.red
                  : available <= lowLevel
                      ? Colors.orange
                      : Colors.green;

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: statusColor.withValues(alpha: 0.15),
                    child: Icon(Icons.inventory, color: statusColor),
                  ),
                  title: Text(docs[i].id),
                  subtitle: Text(
                    'On hand: $onHand · Reserved: $reserved · Available: $available',
                  ),
                  trailing: available <= lowLevel
                      ? const Icon(Icons.warning, color: Colors.orange)
                      : null,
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

  void _showStockIn(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Stock In'),
        content: const Text('Stock-in form will be implemented here.'),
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
