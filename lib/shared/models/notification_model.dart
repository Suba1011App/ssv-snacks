import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  profileChange,
  orderStatus,
  registrationRequest,
  registrationApproved,
  registrationRejected,
  newOrder,
  welcome,
  general;

  static NotificationType fromString(String value) =>
      NotificationType.values.firstWhere(
        (e) => e.name == value,
        orElse: () => NotificationType.general,
      );
}

class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final bool read;
  final DateTime createdAt;
  final Map<String, String> metadata;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.type = NotificationType.general,
    this.read = false,
    required this.createdAt,
    this.metadata = const {},
  });

  AppNotification copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    NotificationType? type,
    bool? read,
    DateTime? createdAt,
    Map<String, String>? metadata,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      read: read ?? this.read,
      createdAt: createdAt ?? this.createdAt,
      metadata: metadata ?? this.metadata,
    );
  }

  factory AppNotification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final ts = data['createdAt'];
    DateTime createdAt;
    if (ts is Timestamp) {
      createdAt = ts.toDate();
    } else if (ts is String) {
      createdAt = DateTime.parse(ts);
    } else {
      createdAt = DateTime.now();
    }

    final rawMeta = data['metadata'] as Map<String, dynamic>? ?? {};
    final metadata = rawMeta.map((k, v) => MapEntry(k, v.toString()));

    return AppNotification(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      type: NotificationType.fromString(data['type'] as String? ?? 'general'),
      read: data['read'] as bool? ?? false,
      createdAt: createdAt,
      metadata: metadata,
    );
  }
}
