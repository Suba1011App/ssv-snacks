import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../shared/utils/gst_calculator.dart';
import '../../../../shared/widgets/status_badge.dart';

class DispatchScreen extends StatelessWidget {
  const DispatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dispatch'),
        leading: _menuButton(context),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('status', whereIn: ['confirmed', 'packed'])
            .orderBy('createdAt')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Text('No orders ready for dispatch'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data()! as Map<String, dynamic>;
              final status = data['status'] as String? ?? '';
              final retailer =
                  data['retailerSnapshot'] as Map<String, dynamic>? ?? {};
              final totals = data['totals'] as Map<String, dynamic>?;
              final grandTotal =
                  (totals?['grandTotal'] as num?)?.toInt() ?? 0;

              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  title: Row(
                    children: [
                      Text(data['orderNo'] as String? ?? '—',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      StatusBadge(status: status),
                      const Spacer(),
                      Text(GstCalculator.formatCurrencyWhole(grandTotal)),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${retailer['shopName'] ?? ''} · ${retailer['area'] ?? ''}',
                    ),
                  ),
                  trailing: _actionButton(status, docs[i].reference),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _actionButton(String status, DocumentReference ref) {
    if (status == 'confirmed') {
      return FilledButton.tonal(
        onPressed: () => ref.update({'status': 'packed'}),
        child: const Text('Pack'),
      );
    }
    if (status == 'packed') {
      return FilledButton(
        onPressed: () => ref.update({'status': 'dispatched'}),
        child: const Text('Dispatch'),
      );
    }
    return const SizedBox.shrink();
  }

  Widget? _menuButton(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= 800) return null;
    return IconButton(
      icon: const Icon(Icons.menu),
      onPressed: () => Scaffold.of(context).openDrawer(),
    );
  }
}
