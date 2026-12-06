import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../shared/models/approval_model.dart';
import '../../../../shared/models/request_model.dart';

class ApprovalFormView extends ConsumerStatefulWidget {
  final String approvalId;
  const ApprovalFormView({super.key, required this.approvalId});

  @override
  ConsumerState<ApprovalFormView> createState() => _ApprovalFormViewState();
}

class _ApprovalFormViewState extends ConsumerState<ApprovalFormView> {
  final _commentsController = TextEditingController();
  static final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  void dispose() {
    _commentsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final approvals = ref.watch(demoApprovalsProvider);
    final ritms = ref.watch(demoRitmsProvider);
    final approval = approvals.where((a) => a.id == widget.approvalId).firstOrNull;

    if (approval == null) {
      return Center(child: Text('Approval not found', style: theme.textTheme.bodyLarge));
    }

    final ritm = ritms.where((r) => r.id == approval.ritmId).firstOrNull;
    final approverUser = DemoData.allUsers.where((u) => u.uid == approval.approver).firstOrNull;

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
              IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/portal/approvals')),
              const SizedBox(width: 8),
              const Icon(Icons.approval_outlined),
              const SizedBox(width: 8),
              Text('Approval — ${ritm?.number ?? approval.ritmId}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(width: 12),
              _buildStateBadge(approval.state),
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
                            Text('Approval Details', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                            const Divider(),
                            _field(theme, 'Requested Item', ritm?.number ?? approval.ritmId),
                            _field(theme, 'Catalog Item', ritm?.catalogItemName ?? ''),
                            _field(theme, 'Approver', approverUser?.name ?? approval.approver),
                            _field(theme, 'State', approval.state.label),
                            _field(theme, 'Created', _dateFmt.format(approval.createdAt)),
                            if (approval.decidedAt != null)
                              _field(theme, 'Decided', _dateFmt.format(approval.decidedAt!)),
                            if (approval.comments != null && approval.comments!.isNotEmpty)
                              _field(theme, 'Comments', approval.comments!),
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
                              Text('Request Variables', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                              const Divider(),
                              for (final entry in ritm.variables.entries)
                                _field(theme, _formatLabel(entry.key), entry.value),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (approval.state == ApprovalState.requested) ...[
                      const SizedBox(height: 24),
                      Card(
                        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Decision', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                              const Divider(),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _commentsController,
                                decoration: InputDecoration(
                                  labelText: 'Comments (optional)',
                                  border: const OutlineInputBorder(),
                                  filled: true,
                                  fillColor: theme.colorScheme.surface,
                                ),
                                maxLines: 3,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  FilledButton.icon(
                                    onPressed: () => _decide(context, approval, ApprovalState.approved),
                                    icon: const Icon(Icons.check, size: 18),
                                    label: const Text('Approve'),
                                    style: FilledButton.styleFrom(backgroundColor: Colors.green.shade700),
                                  ),
                                  const SizedBox(width: 12),
                                  FilledButton.icon(
                                    onPressed: () => _decide(context, approval, ApprovalState.rejected),
                                    icon: const Icon(Icons.close, size: 18),
                                    label: const Text('Reject'),
                                    style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _decide(BuildContext context, Approval approval, ApprovalState decision) {
    final comments = _commentsController.text.trim();

    ref.read(demoApprovalsProvider.notifier).decide(
      approval.id,
      decision,
      comments: comments.isNotEmpty ? comments : null,
    );

    if (decision == ApprovalState.approved) {
      ref.read(demoRitmsProvider.notifier).update(approval.ritmId, newState: RitmState.approved);
      final ritm = ref.read(demoRitmsProvider).where((r) => r.id == approval.ritmId).firstOrNull;
      if (ritm != null) {
        ref.read(demoRequestsProvider.notifier).update(ritm.requestId, RequestState.approved);
      }
    } else {
      ref.read(demoRitmsProvider.notifier).update(approval.ritmId, newState: RitmState.cancelled);
      final ritm = ref.read(demoRitmsProvider).where((r) => r.id == approval.ritmId).firstOrNull;
      if (ritm != null) {
        final allRitmsForReq = ref.read(demoRitmsProvider).where((r) => r.requestId == ritm.requestId).toList();
        final allCancelled = allRitmsForReq.every((r) => r.state == RitmState.cancelled);
        if (allCancelled) {
          ref.read(demoRequestsProvider.notifier).update(ritm.requestId, RequestState.cancelled);
        }
      }
    }

    final label = decision == ApprovalState.approved ? 'approved' : 'rejected';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Request $label successfully'),
        backgroundColor: decision == ApprovalState.approved ? Colors.green.shade700 : Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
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

  Widget _buildStateBadge(ApprovalState state) {
    final (color, label) = switch (state) {
      ApprovalState.requested => (Colors.orange, 'Requested'),
      ApprovalState.approved => (Colors.green, 'Approved'),
      ApprovalState.rejected => (Colors.red, 'Rejected'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
