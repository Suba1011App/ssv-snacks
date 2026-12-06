import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/request_model.dart';

class RequestFormView extends ConsumerWidget {
  final String requestId;
  const RequestFormView({super.key, required this.requestId});

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final requests = ref.watch(demoRequestsProvider);
    final ritms = ref.watch(demoRitmsProvider);
    final req = requests.where((r) => r.id == requestId).firstOrNull;

    if (req == null) {
      return Center(child: Text('Request not found', style: theme.textTheme.bodyLarge));
    }

    final requestedBy = DemoData.allUsers.where((u) => u.uid == req.requestedBy).firstOrNull;
    final reqRitms = ritms.where((r) => r.requestId == req.id).toList();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant)),
          ),
          child: Row(
            children: [
              IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/portal/requests')),
              const SizedBox(width: 8),
              Text(req.number, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(width: 12),
              _buildStateBadge(req.state),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Request Details', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                            const Divider(),
                            _field(theme, 'Number', req.number),
                            _field(theme, 'Requested by', requestedBy?.name ?? req.requestedBy),
                            _field(theme, 'Description', req.description),
                            _field(theme, 'State', req.state.label),
                            _field(theme, 'Opened at', _dateFmt.format(req.openedAt)),
                            if (req.closedAt != null) _field(theme, 'Closed at', _dateFmt.format(req.closedAt!)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Requested Items (${reqRitms.length})', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    if (reqRitms.isEmpty)
                      Text('No requested items', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))
                    else
                      ...reqRitms.map((ritm) => Card(
                        child: ListTile(
                          leading: Icon(Icons.assignment_outlined, color: theme.colorScheme.primary),
                          title: Text(ritm.number, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500)),
                          subtitle: Text(ritm.catalogItemName),
                          trailing: _buildRitmStateBadge(ritm.state),
                          onTap: () => context.go('/portal/ritms/${ritm.id}'),
                        ),
                      )),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _field(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600))),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }

  Widget _buildStateBadge(RequestState state) {
    final (color, label) = switch (state) {
      RequestState.open => (Colors.blue, 'Open'),
      RequestState.approved => (Colors.green, 'Approved'),
      RequestState.closed => (Colors.grey, 'Closed'),
      RequestState.cancelled => (Colors.red, 'Cancelled'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }

  Widget _buildRitmStateBadge(RitmState state) {
    final color = switch (state) {
      RitmState.open => Colors.blue,
      RitmState.approved => Colors.teal,
      RitmState.workInProgress => Colors.orange,
      RitmState.closedComplete => Colors.green,
      RitmState.closedIncomplete => Colors.red,
      RitmState.cancelled => Colors.grey,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(state.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
