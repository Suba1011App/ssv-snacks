import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/request_model.dart';

class SctaskFormView extends ConsumerWidget {
  final String sctaskId;
  const SctaskFormView({super.key, required this.sctaskId});

  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tasks = ref.watch(demoSctasksProvider);
    final ritms = ref.watch(demoRitmsProvider);
    final task = tasks.where((t) => t.id == sctaskId).firstOrNull;

    if (task == null) {
      return Center(child: Text('Task not found', style: theme.textTheme.bodyLarge));
    }

    final ritm = ritms.where((r) => r.id == task.ritmId).firstOrNull;
    final group = DemoData.groups.where((g) => g.id == task.assignmentGroup).firstOrNull;
    final assignedUser = task.assignedTo != null
        ? DemoData.allUsers.where((u) => u.uid == task.assignedTo).firstOrNull
        : null;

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
              IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/portal/sctasks')),
              const SizedBox(width: 8),
              Text(task.number, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(width: 12),
              _buildStateBadge(task.state),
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
                            Text('Catalog Task Details', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                            const Divider(),
                            _field(theme, 'Number', task.number),
                            _fieldLink(context, theme, 'Requested Item', ritm?.number ?? task.ritmId, '/portal/ritms/${task.ritmId}'),
                            _field(theme, 'Short Description', task.shortDescription),
                            _field(theme, 'State', task.state.label),
                            _field(theme, 'Assignment Group', group?.name ?? task.assignmentGroup),
                            _editableAssignedTo(context, ref, theme, task, assignedUser?.name ?? 'Unassigned'),
                            _field(theme, 'Opened', _dateFmt.format(task.openedAt)),
                            if (task.closedAt != null) _field(theme, 'Closed', _dateFmt.format(task.closedAt!)),
                          ],
                        ),
                      ),
                    ),
                    if (ritm != null) ...[
                      const SizedBox(height: 24),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Related Request Variables', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                              const Divider(),
                              for (final entry in ritm.variables.entries)
                                _field(theme, _formatLabel(entry.key), entry.value),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (task.state != SCTaskState.closedComplete && task.state != SCTaskState.cancelled)
                      Row(
                        children: [
                          if (task.state == SCTaskState.open)
                            FilledButton.icon(
                              onPressed: () => _startWork(context, ref, task),
                              icon: const Icon(Icons.play_arrow, size: 18),
                              label: const Text('Start Work'),
                            ),
                          if (task.state == SCTaskState.workInProgress) ...[
                            FilledButton.icon(
                              onPressed: () => _closeTask(context, ref, task, SCTaskState.closedComplete),
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text('Close Complete'),
                              style: FilledButton.styleFrom(backgroundColor: Colors.green.shade700),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton.icon(
                              onPressed: () => _closeTask(context, ref, task, SCTaskState.closedIncomplete),
                              icon: const Icon(Icons.close, size: 18),
                              label: const Text('Close Incomplete'),
                            ),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _startWork(BuildContext context, WidgetRef ref, SCTask task) {
    ref.read(demoSctasksProvider.notifier).update(task.id, newState: SCTaskState.workInProgress, assignedTo: 'uid_owner');
    ref.read(demoRitmsProvider.notifier).update(task.ritmId, newState: RitmState.workInProgress);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task moved to Work in Progress'), behavior: SnackBarBehavior.floating),
    );
  }

  void _closeTask(BuildContext context, WidgetRef ref, SCTask task, SCTaskState newState) {
    ref.read(demoSctasksProvider.notifier).update(task.id, newState: newState);

    final allTasks = ref.read(demoSctasksProvider).where((t) => t.ritmId == task.ritmId).toList();
    final allComplete = allTasks.every((t) => t.state == SCTaskState.closedComplete);
    final anyIncomplete = allTasks.any((t) => t.state == SCTaskState.closedIncomplete);

    if (allComplete) {
      ref.read(demoRitmsProvider.notifier).update(task.ritmId, newState: RitmState.closedComplete);
      _autoCloseReq(ref, task.ritmId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('All tasks complete — RITM fulfilled, record created automatically!'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    } else if (anyIncomplete && allTasks.every((t) => t.state == SCTaskState.closedComplete || t.state == SCTaskState.closedIncomplete)) {
      ref.read(demoRitmsProvider.notifier).update(task.ritmId, newState: RitmState.closedIncomplete);
      _autoCloseReq(ref, task.ritmId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task closed incomplete — RITM marked incomplete'), behavior: SnackBarBehavior.floating),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Task ${newState == SCTaskState.closedComplete ? "completed" : "closed incomplete"}'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  void _autoCloseReq(WidgetRef ref, String ritmId) {
    final ritm = ref.read(demoRitmsProvider).where((r) => r.id == ritmId).firstOrNull;
    if (ritm == null) return;

    final allReqRitms = ref.read(demoRitmsProvider).where((r) => r.requestId == ritm.requestId).toList();
    final allClosed = allReqRitms.every((r) =>
        r.state == RitmState.closedComplete || r.state == RitmState.closedIncomplete || r.state == RitmState.cancelled);

    if (allClosed) {
      ref.read(demoRequestsProvider.notifier).update(ritm.requestId, RequestState.closed);
    }
  }

  String _formatLabel(String key) {
    return key.replaceAll('_', ' ').replaceFirstMapped(RegExp(r'^.'), (m) => m[0]!.toUpperCase());
  }

  Widget _editableAssignedTo(BuildContext context, WidgetRef ref, ThemeData theme, SCTask task, String currentName) {
    final allUsers = DemoData.allUsers;
    final reps = allUsers.where((u) => u.role.name == 'rep' || u.role.name == 'owner').toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 160, child: Text('Assigned To', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600))),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: task.assignedTo,
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('Unassigned')),
                for (final user in reps)
                  DropdownMenuItem(value: user.uid, child: Text('${user.name} (${user.role.name})')),
              ],
              onChanged: (uid) {
                ref.read(demoSctasksProvider.notifier).update(task.id, assignedTo: uid ?? '');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(uid != null ? 'Assigned to ${reps.where((u) => u.uid == uid).firstOrNull?.name ?? uid}' : 'Unassigned'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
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

  Widget _buildStateBadge(SCTaskState state) {
    final color = switch (state) {
      SCTaskState.open => Colors.blue,
      SCTaskState.workInProgress => Colors.orange,
      SCTaskState.closedComplete => Colors.green,
      SCTaskState.closedIncomplete => Colors.red,
      SCTaskState.cancelled => Colors.grey,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(state.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
