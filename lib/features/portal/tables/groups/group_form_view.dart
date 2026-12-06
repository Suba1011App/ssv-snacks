import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../shared/models/user_group_model.dart';
import '../../../../shared/widgets/snow_form_view.dart';
import '../../../../shared/widgets/snow_related_list.dart';
import '../../../../shared/widgets/snow_table_view.dart';

class GroupFormView extends StatelessWidget {
  final String groupId;
  const GroupFormView({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final group = DemoData.groups.where((g) => g.id == groupId).firstOrNull;

    if (group == null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
        const SizedBox(height: 12),
        Text('Group not found', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text('ID: $groupId', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ]));
    }

    final members = DemoData.userGroupMembers.where((m) => m.groupId == group.id).toList();

    return SnowFormView(
      title: group.name,
      onBack: () => context.go('/portal/groups'),
      sections: [
        SnowFormSection(title: 'Group Information', fields: [
          SnowFormField(label: 'Name', value: Text(group.name, style: const TextStyle(fontWeight: FontWeight.w600))),
          SnowFormField(label: 'Type', value: Text(group.type[0].toUpperCase() + group.type.substring(1))),
          SnowFormField(label: 'Description', value: Text(group.description)),
          SnowFormField(label: 'Active', value: Text(group.active ? 'Yes' : 'No')),
        ]),
      ],
      relatedLists: [
        SnowRelatedList<UserGroupMember>(
          title: 'Members',
          columns: [
            SnowColumn(label: 'User Name', cellBuilder: (m) {
              final user = DemoData.allUsers.where((u) => u.uid == m.userId).firstOrNull;
              return Text(user?.name ?? m.userId);
            }),
            SnowColumn(label: 'Role', cellBuilder: (m) {
              final user = DemoData.allUsers.where((u) => u.uid == m.userId).firstOrNull;
              if (user == null) return const Text('-');
              return Text(user.role.name[0].toUpperCase() + user.role.name.substring(1));
            }),
            SnowColumn(label: 'Phone', cellBuilder: (m) {
              final user = DemoData.allUsers.where((u) => u.uid == m.userId).firstOrNull;
              return Text(user?.phone ?? '-');
            }),
          ],
          items: members,
        ),
      ],
    );
  }
}
