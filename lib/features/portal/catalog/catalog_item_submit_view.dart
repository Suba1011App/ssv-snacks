import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/demo/demo_data.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../shared/models/catalog_item_model.dart';
import '../../../shared/models/request_model.dart';
import '../../../shared/models/approval_model.dart';

class CatalogItemSubmitView extends ConsumerStatefulWidget {
  final String catalogItemId;
  const CatalogItemSubmitView({super.key, required this.catalogItemId});

  @override
  ConsumerState<CatalogItemSubmitView> createState() => _CatalogItemSubmitViewState();
}

class _CatalogItemSubmitViewState extends ConsumerState<CatalogItemSubmitView> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String?> _dropdownValues = {};

  CatalogItem? get _item =>
      DemoData.catalogItems.where((i) => i.id == widget.catalogItemId).firstOrNull;

  @override
  void initState() {
    super.initState();
    final item = _item;
    if (item != null) {
      for (final v in item.variables) {
        if (v.type != 'dropdown') {
          _controllers[v.name] = TextEditingController();
        }
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = _item;

    if (item == null) {
      return Center(
        child: Text('Catalog item not found', style: theme.textTheme.bodyLarge),
      );
    }

    final fulfillmentGroup = DemoData.groups
        .where((g) => g.id == item.fulfillmentGroup)
        .firstOrNull;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/portal/catalog'),
                tooltip: 'Back to catalog',
              ),
              const SizedBox(width: 8),
              Icon(item.icon, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    Text(item.category, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: theme.colorScheme.outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.description, style: theme.textTheme.bodyMedium),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(Icons.group_outlined, size: 16, color: theme.colorScheme.onSurfaceVariant),
                                const SizedBox(width: 6),
                                Text(
                                  'Fulfilled by: ${fulfillmentGroup?.name ?? item.fulfillmentGroup}',
                                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                                const SizedBox(width: 16),
                                if (item.approvalRequired) ...[
                                  Icon(Icons.verified_outlined, size: 16, color: theme.colorScheme.tertiary),
                                  const SizedBox(width: 6),
                                  Text('Approval required', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.tertiary)),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text('Fill in the details', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      for (final variable in item.variables) ...[
                        if (variable.type == 'dropdown')
                          _buildDropdown(theme, variable)
                        else
                          _buildTextField(theme, variable),
                        const SizedBox(height: 16),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => context.go('/portal/catalog'),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 12),
                          FilledButton.icon(
                            onPressed: _submit,
                            icon: const Icon(Icons.send, size: 18),
                            label: const Text('Submit Request'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(ThemeData theme, CatalogVariable variable) {
    return TextFormField(
      controller: _controllers[variable.name],
      decoration: InputDecoration(
        labelText: variable.label + (variable.mandatory ? ' *' : ''),
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: theme.colorScheme.surface,
      ),
      maxLines: variable.name.contains('note') || variable.name.contains('justification') || variable.name == 'products' || variable.name == 'address'
          ? 3 : 1,
      validator: variable.mandatory
          ? (v) => (v == null || v.isEmpty) ? '${variable.label} is required' : null
          : null,
    );
  }

  Widget _buildDropdown(ThemeData theme, CatalogVariable variable) {
    return DropdownButtonFormField<String>(
      value: _dropdownValues[variable.name],
      decoration: InputDecoration(
        labelText: variable.label + (variable.mandatory ? ' *' : ''),
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: theme.colorScheme.surface,
      ),
      items: (variable.choices ?? [])
          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
          .toList(),
      onChanged: (v) => setState(() => _dropdownValues[variable.name] = v),
      validator: variable.mandatory
          ? (v) => (v == null || v.isEmpty) ? '${variable.label} is required' : null
          : null,
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final item = _item!;
    final now = DateTime.now();
    final reqCount = ref.read(demoRequestsProvider).length + 1;
    final ritmCount = ref.read(demoRitmsProvider).length + 1;
    final taskCount = ref.read(demoSctasksProvider).length + 1;
    final apprCount = ref.read(demoApprovalsProvider).length + 1;

    final reqId = 'req_gen_$reqCount';
    final ritmId = 'ritm_gen_$ritmCount';
    final reqNumber = 'REQ${(1000 + reqCount).toString().padLeft(7, '0')}';
    final ritmNumber = 'RITM${(1000 + ritmCount).toString().padLeft(7, '0')}';
    final taskNumber = 'SCTASK${(1000 + taskCount).toString().padLeft(7, '0')}';

    final variables = <String, String>{};
    for (final v in item.variables) {
      if (v.type == 'dropdown') {
        variables[v.name] = _dropdownValues[v.name] ?? '';
      } else {
        variables[v.name] = _controllers[v.name]?.text ?? '';
      }
    }

    final description = _buildDescription(item, variables);

    ref.read(demoRequestsProvider.notifier).add(ServiceRequest(
      id: reqId, number: reqNumber,
      requestedBy: 'uid_owner',
      description: description,
      state: RequestState.open,
      openedAt: now,
    ));

    ref.read(demoRitmsProvider.notifier).add(RequestedItem(
      id: ritmId, number: ritmNumber,
      requestId: reqId, catalogItemId: item.id,
      catalogItemName: item.name,
      state: RitmState.open,
      assignmentGroup: item.fulfillmentGroup,
      variables: variables,
      openedAt: now,
    ));

    ref.read(demoSctasksProvider.notifier).add(SCTask(
      id: 'sctask_gen_$taskCount', number: taskNumber,
      ritmId: ritmId,
      shortDescription: 'Fulfill: ${item.name}',
      state: SCTaskState.open,
      assignmentGroup: item.fulfillmentGroup,
      openedAt: now,
    ));

    if (item.approvalRequired) {
      ref.read(demoApprovalsProvider.notifier).add(Approval(
        id: 'appr_gen_$apprCount', ritmId: ritmId,
        approver: 'uid_owner',
        state: ApprovalState.requested,
        createdAt: now,
      ));
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Request $reqNumber submitted! REQ + RITM + SCTASK${item.approvalRequired ? " + Approval" : ""} created.'),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
    context.go('/portal/requests/$reqId');
  }

  String _buildDescription(CatalogItem item, Map<String, String> vars) {
    return switch (item.id) {
      'sc_new_user' => '${item.name} — ${vars['user_name']} as ${vars['role']}',
      'sc_new_order' => '${item.name} — ${vars['retailer']}',
      'sc_new_product' => '${item.name} — ${vars['product_name']}',
      'sc_new_category' => '${item.name} — ${vars['category_name']}',
      'sc_new_retailer' => '${item.name} — ${vars['shop_name']}',
      _ => item.name,
    };
  }
}
