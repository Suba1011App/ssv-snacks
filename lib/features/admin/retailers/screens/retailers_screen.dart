import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RetailersScreen extends StatelessWidget {
  const RetailersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Retailers'),
          leading: _menuButton(context),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Active'),
              Tab(text: 'Inactive'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _RetailerList(status: 'pending'),
            _RetailerList(status: 'active'),
            _RetailerList(status: 'inactive'),
          ],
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

class _RetailerList extends StatelessWidget {
  const _RetailerList({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('retailers')
          .where('status', isEqualTo: status)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(child: Text('No $status retailers'));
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
                    (data['shopName'] as String? ?? '?')[0].toUpperCase(),
                  ),
                ),
                title: Text(data['shopName'] as String? ?? ''),
                subtitle: Text(
                  '${data['ownerName'] ?? ''} · ${data['area'] ?? ''} · ${data['phone'] ?? ''}',
                ),
                trailing: status == 'pending'
                    ? FilledButton(
                        onPressed: () =>
                            docs[i].reference.update({'status': 'active'}),
                        child: const Text('Approve'),
                      )
                    : null,
              ),
            );
          },
        );
      },
    );
  }
}
