import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../shared/utils/gst_calculator.dart';

class PriceListScreen extends StatelessWidget {
  const PriceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Price List'),
        leading: _menuButton(context),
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
            return const Center(child: Text('No products'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Product')),
                DataColumn(label: Text('Pack')),
                DataColumn(label: Text('Pkt/Ctn')),
                DataColumn(label: Text('MRP'), numeric: true),
                DataColumn(label: Text('Price/Pkt'), numeric: true),
                DataColumn(label: Text('Ctn Price'), numeric: true),
              ],
              rows: [
                for (final doc in docs)
                  for (final v in (doc.data()! as Map<String, dynamic>)['variants']
                          as List<dynamic>? ??
                      [])
                    DataRow(cells: [
                      DataCell(Text(
                          (doc.data()! as Map<String, dynamic>)['name'] as String? ?? '')),
                      DataCell(
                          Text((v as Map<String, dynamic>)['packLabel'] as String? ?? '')),
                      DataCell(Text('${v['packetsPerCarton'] ?? 0}')),
                      DataCell(Text(GstCalculator.formatCurrency(
                          (v['mrp'] as num?)?.toDouble() ?? 0))),
                      DataCell(Text(GstCalculator.formatCurrency(
                          (v['price'] as num?)?.toDouble() ?? 0))),
                      DataCell(Text(GstCalculator.formatCurrency(
                          ((v['price'] as num?)?.toDouble() ?? 0) *
                              ((v['packetsPerCarton'] as num?)?.toInt() ?? 1)))),
                    ]),
              ],
            ),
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
}
