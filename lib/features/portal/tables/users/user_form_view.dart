import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/demo/demo_data.dart';
import '../../../../shared/models/user_group_model.dart';
import '../../../../shared/widgets/snow_form_view.dart';
import '../../../../shared/widgets/snow_related_list.dart';
import '../../../../shared/widgets/snow_table_view.dart';

class UserFormView extends StatelessWidget {
  final String userId;
  const UserFormView({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = DemoData.allUsers.where((u) => u.uid == userId).firstOrNull;

    if (user == null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
        const SizedBox(height: 12),
        Text('User not found', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text('UID: $userId', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ]));
    }

    final memberships = DemoData.userGroupMembers.where((m) => m.userId == user.uid).toList();

    return SnowFormView(
      title: user.name,
      onBack: () => context.go('/portal/users'),
      sections: [
        SnowFormSection(title: 'User Information', fields: [
          SnowFormField(label: 'Name', value: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w600))),
          SnowFormField(label: 'Phone', value: Text(user.phone)),
          SnowFormField(label: 'Role', value: Text(user.role.name[0].toUpperCase() + user.role.name.substring(1))),
          SnowFormField(label: 'Active', value: Text(user.active ? 'Yes' : 'No')),
          SnowFormField(label: 'UID', value: Text(user.uid, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
        ]),
        SnowFormSection(title: 'Linked Records', fields: [
          SnowFormField(label: 'Rep ID', value: Text(user.repId ?? '-')),
          SnowFormField(label: 'Retailer ID', value: Text(user.retailerId ?? '-')),
        ]),
      ],
      relatedLists: [
        SnowRelatedList<UserGroupMember>(
          title: 'Group Memberships',
          columns: [
            SnowColumn(label: 'Group Name', cellBuilder: (m) {
              final group = DemoData.groups.where((g) => g.id == m.groupId).firstOrNull;
              return Text(group?.name ?? m.groupId);
            }),
            SnowColumn(label: 'Type', cellBuilder: (m) {
              final group = DemoData.groups.where((g) => g.id == m.groupId).firstOrNull;
              final t = group?.type ?? '';
              return Text(t.isNotEmpty ? t[0].toUpperCase() + t.substring(1) : '-');
            }),
            SnowColumn(label: 'Description', cellBuilder: (m) {
              final group = DemoData.groups.where((g) => g.id == m.groupId).firstOrNull;
              return Text(group?.description ?? '-');
            }),
          ],
          items: memberships,
        ),
      ],
    );
  }
}
