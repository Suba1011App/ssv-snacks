import 'package:flutter/material.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        leading: _menuButton(context),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ReportTile(
            icon: Icons.trending_up,
            title: 'Sales Summary',
            subtitle: 'Orders, value, GST collected by date range',
          ),
          _ReportTile(
            icon: Icons.inventory_2,
            title: 'Sales by Product',
            subtitle: 'Packets and value per variant',
          ),
          _ReportTile(
            icon: Icons.store,
            title: 'Sales by Retailer',
            subtitle: 'Orders, value, last order date',
          ),
          _ReportTile(
            icon: Icons.people,
            title: 'Sales by Rep',
            subtitle: 'Orders booked and value',
          ),
          _ReportTile(
            icon: Icons.swap_vert,
            title: 'Stock Movements',
            subtitle: 'In, dispatch, adjustments with reasons',
          ),
          _ReportTile(
            icon: Icons.receipt,
            title: 'Invoice Register',
            subtitle: 'For GST filing — invoice list with tax breakup',
          ),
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

class _ReportTile extends StatelessWidget {
  const _ReportTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title report — coming soon')),
          );
        },
      ),
    );
  }
}
