import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../shared/models/registration_request_model.dart';
import '../../../../shared/models/user_model.dart';
import '../../../../shared/models/retailer_model.dart';
import '../../../../shared/models/notification_model.dart';
import '../../../../core/demo/demo_providers.dart';

final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

class RegistrationListView extends ConsumerStatefulWidget {
  const RegistrationListView({super.key});

  @override
  ConsumerState<RegistrationListView> createState() => _RegistrationListViewState();
}

class _RegistrationListViewState extends ConsumerState<RegistrationListView> {
  String _search = '';
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allRequests = ref.watch(demoRegistrationRequestsProvider);
    var requests = allRequests.toList();

    if (_filter == 'pending') {
      requests = requests.where((r) => r.status == RegistrationStatus.pending).toList();
    } else if (_filter == 'approved') {
      requests = requests.where((r) => r.status == RegistrationStatus.approved).toList();
    } else if (_filter == 'rejected') {
      requests = requests.where((r) => r.status == RegistrationStatus.rejected).toList();
    }

    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      requests = requests.where((r) =>
        r.name.toLowerCase().contains(q) ||
        r.shopName.toLowerCase().contains(q) ||
        r.phone.contains(q)
      ).toList();
    }

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Row(
              children: [
                Text('Registration Requests', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                Text('${requests.length} records', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: InputDecoration(
                      hintText: 'Search registrations...',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHighest,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'all', label: Text('All')),
                    ButtonSegment(value: 'pending', label: Text('Pending')),
                    ButtonSegment(value: 'approved', label: Text('Approved')),
                    ButtonSegment(value: 'rejected', label: Text('Rejected')),
                  ],
                  selected: {_filter},
                  onSelectionChanged: (v) => setState(() => _filter = v.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: requests.isEmpty
                ? Center(child: Text('No registration requests found', style: theme.textTheme.bodyLarge))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final req = requests[index];
                      return _RegistrationCard(request: req);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _RegistrationCard extends ConsumerWidget {
  final RegistrationRequest request;
  const _RegistrationCard({required this.request});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final statusColor = switch (request.status) {
      RegistrationStatus.pending => Colors.orange,
      RegistrationStatus.approved => Colors.green,
      RegistrationStatus.rejected => Colors.red,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(request.name[0].toUpperCase(), style: TextStyle(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(request.shopName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                      Text(request.name, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                Chip(
                  label: Text(request.status.label.toUpperCase(), style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.w600)),
                  backgroundColor: statusColor.withValues(alpha: 0.1),
                  side: BorderSide.none,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
            const Divider(height: 24),
            _InfoRow(icon: Icons.phone_outlined, label: 'Phone', value: request.phone),
            _InfoRow(icon: Icons.location_on_outlined, label: 'Address', value: request.address),
            _InfoRow(icon: Icons.map_outlined, label: 'Area', value: '${request.area}, ${request.state}'),
            if (request.gstin != null)
              _InfoRow(icon: Icons.receipt_outlined, label: 'GSTIN', value: request.gstin!),
            _InfoRow(icon: Icons.calendar_today_outlined, label: 'Requested', value: _dateFmt.format(request.createdAt)),
            if (request.decidedAt != null)
              _InfoRow(icon: Icons.check_circle_outlined, label: 'Decided', value: _dateFmt.format(request.decidedAt!)),
            if (request.decisionNote != null && request.decisionNote!.isNotEmpty)
              _InfoRow(icon: Icons.note_outlined, label: 'Note', value: request.decisionNote!),
            if (request.status == RegistrationStatus.pending) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: () => _approveRegistration(context, ref),
                    icon: const Icon(Icons.check),
                    label: const Text('Approve'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () => _rejectRegistration(context, ref),
                    icon: Icon(Icons.close, color: theme.colorScheme.error),
                    label: Text('Reject', style: TextStyle(color: theme.colorScheme.error)),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _approveRegistration(BuildContext context, WidgetRef ref) {
    ref.read(demoRegistrationRequestsProvider.notifier).decide(
      request.id, RegistrationStatus.approved, note: 'Approved by owner.',
    );

    final newUid = 'uid_${request.id}';
    final newRetailerId = 'ret_${request.id}';

    ref.read(demoAllUsersProvider.notifier).add(
      AppUser(
        uid: newUid,
        role: UserRole.retailer,
        name: request.name,
        phone: request.phone,
        retailerId: newRetailerId,
      ),
    );

    ref.read(demoRetailersStateProvider.notifier).add(
      Retailer(
        id: newRetailerId,
        shopName: request.shopName,
        ownerName: request.name,
        phone: request.phone,
        address: request.address,
        area: request.area,
        state: request.state,
        gstin: request.gstin,
        repId: '',
        status: RetailerStatus.active,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    ref.read(demoNotificationsProvider.notifier).add(
      AppNotification(
        id: 'notif_welcome_${request.id}',
        userId: newUid,
        title: 'Welcome to SSV Snacks!',
        body: 'Your registration has been approved successfully. '
            'You are now a registered user of SSV Snacks. '
            'You can start exploring products and placing orders.',
        type: NotificationType.welcome,
        createdAt: DateTime.now(),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${request.shopName} approved and user created!')),
    );
  }

  void _rejectRegistration(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) {
        final noteCtrl = TextEditingController();
        return AlertDialog(
          title: const Text('Reject Registration'),
          content: TextField(
            controller: noteCtrl,
            decoration: const InputDecoration(
              labelText: 'Reason (optional)',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                ref.read(demoRegistrationRequestsProvider.notifier).decide(
                  request.id, RegistrationStatus.rejected, note: noteCtrl.text.trim(),
                );

                ref.read(demoNotificationsProvider.notifier).add(
                  AppNotification(
                    id: 'notif_reject_${request.id}',
                    userId: 'uid_${request.id}',
                    title: 'Registration Rejected',
                    body: 'Your registration for SSV Snacks has been rejected.'
                        '${noteCtrl.text.trim().isNotEmpty ? '\nReason: ${noteCtrl.text.trim()}' : ''}',
                    type: NotificationType.registrationRejected,
                    createdAt: DateTime.now(),
                  ),
                );

                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${request.shopName} registration rejected.')),
                );
              },
              child: const Text('Reject'),
            ),
          ],
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          SizedBox(width: 80, child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
