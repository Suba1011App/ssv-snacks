import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/order_model.dart';
import '../../shared/models/product_model.dart';
import '../../shared/models/category_model.dart';
import '../../shared/models/user_group_model.dart';
import '../../shared/models/request_model.dart';
import '../../shared/models/approval_model.dart';
import '../../shared/models/notification_model.dart';
import '../../shared/models/registration_request_model.dart';
import '../../shared/models/retailer_model.dart';
import 'demo_data.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

final demoRoleProvider = StateProvider<UserRole>((ref) => UserRole.retailer);

final demoCurrentUserProvider = Provider<AppUser>((ref) {
  final role = ref.watch(demoRoleProvider);
  final users = ref.watch(demoAllUsersProvider);
  final defaultUid = switch (role) {
    UserRole.owner => 'uid_owner',
    UserRole.rep => 'uid_ravi',
    UserRole.retailer => 'uid_lakshmi',
  };
  return users.firstWhere((u) => u.uid == defaultUid, orElse: () => DemoData.ownerUser);
});

final demoOrdersProvider = Provider<List<Order>>((ref) => DemoData.orders);

final demoRetailerOrdersProvider = Provider<List<Order>>((ref) {
  final user = ref.watch(demoCurrentUserProvider);
  return DemoData.orders
      .where((o) => o.retailerId == user.retailerId)
      .toList();
});

final demoRepOrdersProvider = Provider<List<Order>>((ref) {
  final user = ref.watch(demoCurrentUserProvider);
  final assignedRetailerIds = DemoData.retailers
      .where((r) => r.repId == user.repId)
      .map((r) => r.id)
      .toSet();
  return DemoData.orders
      .where((o) => assignedRetailerIds.contains(o.retailerId))
      .toList();
});

final demoAllUsersProvider =
    StateNotifierProvider<UsersNotifier, List<AppUser>>(
  (ref) => UsersNotifier(),
);

final demoGroupsProvider =
    Provider<List<UserGroup>>((ref) => DemoData.groups);

final demoUserGroupMembersProvider =
    Provider<List<UserGroupMember>>((ref) => DemoData.userGroupMembers);

final demoCategoriesProvider =
    Provider<List<Category>>((ref) => DemoData.categories);

final demoProductsProvider =
    Provider<List<Product>>((ref) => DemoData.products);

final demoSelectedCategoryProvider = StateProvider<String?>((ref) => null);

final demoSearchQueryProvider = StateProvider<String>((ref) => '');

final demoFilteredProductsProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(demoProductsProvider);
  final category = ref.watch(demoSelectedCategoryProvider);
  final query = ref.watch(demoSearchQueryProvider).toLowerCase();

  var filtered = products.where((p) => p.active).toList();

  if (category != null) {
    filtered = filtered.where((p) => p.categoryId == category).toList();
  }

  if (query.isNotEmpty) {
    filtered =
        filtered.where((p) => p.name.toLowerCase().contains(query)).toList();
  }

  return filtered;
});

// ── Mutable Request Management Providers ──

final demoRequestsProvider =
    StateNotifierProvider<RequestsNotifier, List<ServiceRequest>>(
  (ref) => RequestsNotifier(),
);

class RequestsNotifier extends StateNotifier<List<ServiceRequest>> {
  RequestsNotifier() : super(List.of(DemoData.requests));

  void update(String id, RequestState newState) {
    state = [
      for (final r in state)
        if (r.id == id)
          r.copyWith(
            state: newState,
            closedAt: (newState == RequestState.closed || newState == RequestState.cancelled)
                ? DateTime.now()
                : null,
          )
        else
          r,
    ];
  }

  void add(ServiceRequest req) {
    state = [...state, req];
  }
}

final demoRitmsProvider =
    StateNotifierProvider<RitmsNotifier, List<RequestedItem>>(
  (ref) => RitmsNotifier(),
);

class RitmsNotifier extends StateNotifier<List<RequestedItem>> {
  RitmsNotifier() : super(List.of(DemoData.ritms));

  void update(String id, {RitmState? newState, String? assignedTo}) {
    state = [
      for (final r in state)
        if (r.id == id)
          r.copyWith(
            state: newState,
            assignedTo: assignedTo,
            closedAt: (newState == RitmState.closedComplete || newState == RitmState.closedIncomplete || newState == RitmState.cancelled)
                ? DateTime.now()
                : null,
          )
        else
          r,
    ];
  }

  void add(RequestedItem ritm) {
    state = [...state, ritm];
  }
}

final demoSctasksProvider =
    StateNotifierProvider<SctasksNotifier, List<SCTask>>(
  (ref) => SctasksNotifier(),
);

class SctasksNotifier extends StateNotifier<List<SCTask>> {
  SctasksNotifier() : super(List.of(DemoData.sctasks));

  void update(String id, {SCTaskState? newState, String? assignedTo}) {
    state = [
      for (final t in state)
        if (t.id == id)
          t.copyWith(
            state: newState,
            assignedTo: assignedTo,
            closedAt: (newState == SCTaskState.closedComplete || newState == SCTaskState.closedIncomplete || newState == SCTaskState.cancelled)
                ? DateTime.now()
                : null,
          )
        else
          t,
    ];
  }

  void add(SCTask task) {
    state = [...state, task];
  }
}

final demoApprovalsProvider =
    StateNotifierProvider<ApprovalsNotifier, List<Approval>>(
  (ref) => ApprovalsNotifier(),
);

class ApprovalsNotifier extends StateNotifier<List<Approval>> {
  ApprovalsNotifier() : super(List.of(DemoData.approvals));

  void decide(String id, ApprovalState decision, {String? comments}) {
    state = [
      for (final a in state)
        if (a.id == id)
          a.copyWith(state: decision, comments: comments, decidedAt: DateTime.now())
        else
          a,
    ];
  }

  void add(Approval approval) {
    state = [...state, approval];
  }
}

final demoPendingApprovalsProvider = Provider<List<Approval>>((ref) {
  final approvals = ref.watch(demoApprovalsProvider);
  return approvals.where((a) => a.state == ApprovalState.requested).toList();
});

// ── Mutable Users Provider ──

class UsersNotifier extends StateNotifier<List<AppUser>> {
  UsersNotifier() : super(List.of(DemoData.allUsers));

  void update(String uid, {String? name, String? phone, bool? active}) {
    state = [
      for (final u in state)
        if (u.uid == uid)
          u.copyWith(name: name, phone: phone, active: active)
        else
          u,
    ];
  }

  void add(AppUser user) {
    state = [...state, user];
  }
}

// ── Mutable Retailers Provider ──

final demoRetailersProvider =
    StateNotifierProvider<RetailersNotifier, List<Retailer>>(
  (ref) => RetailersNotifier(),
);

class RetailersNotifier extends StateNotifier<List<Retailer>> {
  RetailersNotifier() : super(List.of(DemoData.retailers));

  void update(String id, {String? shopName, String? ownerName, String? phone, String? address, String? area, RetailerStatus? status}) {
    state = [
      for (final r in state)
        if (r.id == id)
          r.copyWith(
            shopName: shopName,
            ownerName: ownerName,
            phone: phone,
            address: address,
            area: area,
            status: status,
            updatedAt: DateTime.now(),
          )
        else
          r,
    ];
  }

  void add(Retailer retailer) {
    state = [...state, retailer];
  }
}

// ── Notifications Provider ──

final demoNotificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotification>>(
  (ref) => NotificationsNotifier(),
);

class NotificationsNotifier extends StateNotifier<List<AppNotification>> {
  NotificationsNotifier() : super(List.of(DemoData.notifications));

  void add(AppNotification notification) {
    state = [notification, ...state];
  }

  void markRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(read: true) else n,
    ];
  }

  void markAllRead(String userId) {
    state = [
      for (final n in state)
        if (n.userId == userId && !n.read) n.copyWith(read: true) else n,
    ];
  }
}

final demoUnreadCountProvider = Provider.family<int, String>((ref, userId) {
  final notifications = ref.watch(demoNotificationsProvider);
  return notifications.where((n) => n.userId == userId && !n.read).length;
});

final demoUserNotificationsProvider = Provider.family<List<AppNotification>, String>((ref, userId) {
  final notifications = ref.watch(demoNotificationsProvider);
  return notifications.where((n) => n.userId == userId).toList();
});

// ── Registration Requests Provider ──

final demoRegistrationRequestsProvider =
    StateNotifierProvider<RegistrationRequestsNotifier, List<RegistrationRequest>>(
  (ref) => RegistrationRequestsNotifier(),
);

class RegistrationRequestsNotifier extends StateNotifier<List<RegistrationRequest>> {
  RegistrationRequestsNotifier() : super(List.of(DemoData.registrationRequests));

  void add(RegistrationRequest request) {
    state = [...state, request];
  }

  void decide(String id, RegistrationStatus status, {String? note}) {
    state = [
      for (final r in state)
        if (r.id == id)
          r.copyWith(status: status, decidedAt: DateTime.now(), decisionNote: note)
        else
          r,
    ];
  }
}

final demoPendingRegistrationsProvider = Provider<List<RegistrationRequest>>((ref) {
  final requests = ref.watch(demoRegistrationRequestsProvider);
  return requests.where((r) => r.status == RegistrationStatus.pending).toList();
});
