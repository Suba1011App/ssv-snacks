import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../shared/models/notification_model.dart';
import '../../core/demo/demo_providers.dart';

final _timeFmt = DateFormat('dd MMM, hh:mm a');

class NotificationListPage extends ConsumerWidget {
  final String userId;
  const NotificationListPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(demoUserNotificationsProvider(userId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (notifications.any((n) => !n.read))
            TextButton(
              onPressed: () => ref.read(demoNotificationsProvider.notifier).markAllRead(userId),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.notifications_none, size: 64, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text('No notifications yet', style: theme.textTheme.titleMedium),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(8),
              itemCount: notifications.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final n = notifications[index];
                return _NotificationTile(notification: n);
              },
            ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  final AppNotification notification;
  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final icon = _iconForType(notification.type);
    final color = _colorForType(notification.type);

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        notification.title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: notification.read ? FontWeight.normal : FontWeight.bold,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(notification.body, style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(
            _timeFmt.format(notification.createdAt),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
      tileColor: notification.read ? null : theme.colorScheme.primaryContainer.withValues(alpha: 0.15),
      onTap: () {
        if (!notification.read) {
          ref.read(demoNotificationsProvider.notifier).markRead(notification.id);
        }
      },
    );
  }

  IconData _iconForType(NotificationType type) => switch (type) {
    NotificationType.orderStatus => Icons.local_shipping_outlined,
    NotificationType.profileChange => Icons.person_outlined,
    NotificationType.registrationRequest => Icons.person_add_outlined,
    NotificationType.registrationApproved => Icons.check_circle_outlined,
    NotificationType.registrationRejected => Icons.cancel_outlined,
    NotificationType.newOrder => Icons.receipt_long_outlined,
    NotificationType.welcome => Icons.celebration_outlined,
    NotificationType.general => Icons.notifications_outlined,
  };

  Color _colorForType(NotificationType type) => switch (type) {
    NotificationType.orderStatus => Colors.blue,
    NotificationType.profileChange => Colors.orange,
    NotificationType.registrationRequest => Colors.purple,
    NotificationType.registrationApproved => Colors.green,
    NotificationType.registrationRejected => Colors.red,
    NotificationType.newOrder => Colors.indigo,
    NotificationType.welcome => Colors.teal,
    NotificationType.general => Colors.grey,
  };
}
