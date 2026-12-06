import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/request_model.dart';
import '../../../../shared/models/approval_model.dart';

class RitmFormView extends ConsumerWidget {
  final String ritmId;
  const RitmFormView({super.key, required this.ritmId});

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ritms = ref.watch(demoRitmsProvider);
    final tasks = ref.watch(demoSctasksProvider);
    final approvals = ref.watch(demoApprovalsProvider);
    final ritm = ritms.where((r) => r.id == ritmId).firstOrNull;

    if (ritm == null) {
      return Center(child: Text('Requested item not found', style: theme.textTheme.bodyLarge));
    }

    final req = ref.watch(demoRequestsProvider).where((r) => r.id == ritm.requestId).firstOrNull;
    final group = DemoData.groups.where((g) => g.id == ritm.assignmentGroup).firstOrNull;
    final assignedUser = ritm.assignedTo != null
        ? DemoData.allUsers.where((u) => u.uid == ritm.assignedTo).firstOrNull
        : null;
    final ritmTasks = tasks.where((t) => t.ritmId == ritm.id).toList();
    final ritmApproval = approvals.where((a) => a.ritmId == ritm.id).firstOrNull;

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
              IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/portal/ritms')),
              const SizedBox(width: 8),
              Text(ritm.number, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(width: 12),
              _buildStateBadge(ritm.state),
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
                            Text('Requested Item Details', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                            const Divider(),
                            _field(theme, 'Number', ritm.number),
                            _fieldLink(context, theme, 'Request', req?.number ?? ritm.requestId, '/portal/requests/${ritm.requestId}'),
                            _field(theme, 'Catalog Item', ritm.catalogItemName),
                            _field(theme, 'State', ritm.state.label),
                            _field(theme, 'Assignment Group', group?.name ?? ritm.assignmentGroup),
                            _field(theme, 'Assigned To', assignedUser?.name ?? 'Unassigned'),
                            _field(theme, 'Opened', _dateFmt.format(ritm.openedAt)),
                            if (ritm.closedAt != null) _field(theme, 'Closed', _dateFmt.format(ritm.closedAt!)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Variables', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                            const Divider(),
                            for (final entry in ritm.variables.entries)
                              _field(theme, _formatLabel(entry.key), entry.value),
                          ],
                        ),
                      ),
                    ),
                    if (ritmApproval != null) ...[
                      const SizedBox(height: 24),
                      Card(
                        color: ritmApproval.state == ApprovalState.requested
                            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.2)
                            : null,
                        child: ListTile(
                          leading: Icon(
                            ritmApproval.state == ApprovalState.approved
                                ? Icons.check_circle
                                : ritmApproval.state == ApprovalState.rejected
                                    ? Icons.cancel
                                    : Icons.pending,
                            color: switch (ritmApproval.state) {
                              ApprovalState.approved => Colors.green,
                              ApprovalState.rejected => Colors.red,
                              ApprovalState.requested => Colors.orange,
                            },
                          ),
                          title: Text('Approval: ${ritmApproval.state.label}'),
                          subtitle: ritmApproval.comments != null
                              ? Text(ritmApproval.comments!)
                              : const Text('Pending decision'),
                          trailing: ritmApproval.state == ApprovalState.requested
                              ? FilledButton(
                                  onPressed: () => context.go('/portal/approvals/${ritmApproval.id}'),
                                  child: const Text('Review'),
                                )
                              : null,
                          onTap: () => context.go('/portal/approvals/${ritmApproval.id}'),
                        ),
                      ),
                    ],
                    if (ritm.state == RitmState.closedComplete) ...[
                      const SizedBox(height: 24),
                      Card(
                        color: Colors.green.withValues(alpha: 0.08),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              Icon(Icons.auto_awesome, color: Colors.green.shade700, size: 32),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Record Created', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: Colors.green.shade700)),
                                    const SizedBox(height: 4),
                                    Text(
                                      _fulfillmentMessage(ritm),
                                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.green.shade800),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text('Catalog Tasks (${ritmTasks.length})', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    if (ritmTasks.isEmpty)
                      Text('No tasks', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))
                    else
                      ...ritmTasks.map((task) {
                        final taskGroup = DemoData.groups.where((g) => g.id == task.assignmentGroup).firstOrNull;
                        return Card(
                          child: ListTile(
                            leading: Icon(Icons.task_outlined, color: theme.colorScheme.primary),
                            title: Text(task.number, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w500)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(task.shortDescription),
                                Text('Group: ${taskGroup?.name ?? task.assignmentGroup}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                              ],
                            ),
                            trailing: _buildTaskStateBadge(task.state),
                            isThreeLine: true,
                            onTap: () => context.go('/portal/sctasks/${task.id}'),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _fulfillmentMessage(RequestedItem ritm) {
    return switch (ritm.catalogItemId) {
      'sc_new_retailer' => 'Retailer "${ritm.variables['shop_name']}" has been created and activated.',
      'sc_new_product' => 'Product "${ritm.variables['product_name']}" has been added to the catalog.',
      'sc_new_user' => 'User account for "${ritm.variables['user_name']}" has been created with role ${ritm.variables['role']}.',
      'sc_new_category' => 'Category "${ritm.variables['category_name']}" has been created.',
      'sc_new_order' => 'Order for ${ritm.variables['retailer']} has been created and confirmed.',
      _ => 'Record has been created successfully.',
    };
  }

  String _formatLabel(String key) {
    return key.replaceAll('_', ' ').replaceFirstMapped(RegExp(r'^.'), (m) => m[0]!.toUpperCase());
  }

  Widget _field(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 160, child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600))),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }

  Widget _fieldLink(BuildContext context, ThemeData theme, String label, String value, String route) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 160, child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600))),
          Expanded(
            child: GestureDetector(
              onTap: () => context.go(route),
              child: Text(value, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary, decoration: TextDecoration.underline)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStateBadge(RitmState state) {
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
      child: Text(state.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }

  Widget _buildTaskStateBadge(SCTaskState state) {
    final color = switch (state) {
      SCTaskState.open => Colors.blue,
      SCTaskState.workInProgress => Colors.orange,
      SCTaskState.closedComplete => Colors.green,
      SCTaskState.closedIncomplete => Colors.red,
      SCTaskState.cancelled => Colors.grey,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(state.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
