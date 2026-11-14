import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../shared/utils/gst_calculator.dart';
import '../../../../shared/widgets/status_badge.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  static const _statuses = [
    'all',
    'placed',
    'confirmed',
    'packed',
    'dispatched',
    'delivered',
    'cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: _statuses.length, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        leading: _menuButton(context),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: [
            for (final s in _statuses)
              Tab(text: s == 'all' ? 'All' : s[0].toUpperCase() + s.substring(1)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          for (final s in _statuses) _OrderList(status: s),
        ],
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

class _OrderList extends StatelessWidget {
  const _OrderList({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var query = FirebaseFirestore.instance
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .limit(100);

    if (status != 'all') {
      query = query.where('status', isEqualTo: status);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(child: Text('No $status orders'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final data = docs[i].data()! as Map<String, dynamic>;
            final retailer =
                data['retailerSnapshot'] as Map<String, dynamic>? ?? {};
            final totals = data['totals'] as Map<String, dynamic>?;
            final grandTotal = (totals?['grandTotal'] as num?)?.toInt() ?? 0;

            return Card(
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: Row(
                  children: [
                    Text(data['orderNo'] as String? ?? '—',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    StatusBadge(status: data['status'] as String? ?? 'placed'),
                    const Spacer(),
                    Text(GstCalculator.formatCurrencyWhole(grandTotal),
                        style: theme.textTheme.titleSmall),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(retailer['shopName'] as String? ?? ''),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
