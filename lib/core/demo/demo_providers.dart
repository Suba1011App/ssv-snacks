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
import '../../shared/models/stock_model.dart';
import '../../shared/models/rep_model.dart';
import '../../shared/models/business_settings_model.dart';
import '../firebase/firestore_providers.dart';
import 'demo_data.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

final demoRoleProvider = StateProvider<UserRole>((ref) => UserRole.retailer);

final firebaseUserOverrideProvider = StateProvider<AppUser?>((ref) => null);

// True when the app is running with Firebase (not demo_main.dart)
final isFirebaseModeProvider = StateProvider<bool>((ref) => false);

// Callback for sign out (set by app.dart when in Firebase mode)
final signOutCallbackProvider = StateProvider<VoidCallback?>((ref) => null);

final demoCurrentUserProvider = Provider<AppUser>((ref) {
  final override = ref.watch(firebaseUserOverrideProvider);
  if (override != null) return override;
  final role = ref.watch(demoRoleProvider);
  final users = ref.watch(demoAllUsersProvider);
  final defaultUid = switch (role) {
    UserRole.owner => 'uid_owner',
    UserRole.rep => 'uid_ravi',
    UserRole.retailer => 'uid_lakshmi',
  };
  return users.firstWhere((u) => u.uid == defaultUid, orElse: () => DemoData.ownerUser);
});

// ── Orders: Firestore in Firebase mode, demo data otherwise ──
final demoOrdersProvider = Provider<List<Order>>((ref) {
  final isFirebase = ref.watch(isFirebaseModeProvider);
  if (isFirebase) {
    final async = ref.watch(firestoreOrdersProvider);
    return async.valueOrNull ?? [];
  }
  return DemoData.orders;
});

final demoRetailerOrdersProvider = Provider<List<Order>>((ref) {
  final isFirebase = ref.watch(isFirebaseModeProvider);
  final user = ref.watch(demoCurrentUserProvider);
  if (isFirebase) {
    final async = ref.watch(firestoreOrdersProvider);
    final allOrders = async.valueOrNull ?? [];
    return allOrders.where((o) => o.retailerId == user.retailerId).toList();
  }
  return DemoData.orders
      .where((o) => o.retailerId == user.retailerId)
      .toList();
});

final demoRepOrdersProvider = Provider<List<Order>>((ref) {
  final isFirebase = ref.watch(isFirebaseModeProvider);
  final user = ref.watch(demoCurrentUserProvider);
  if (isFirebase) {
    final retailers = ref.watch(demoRetailersProvider);
    final assignedRetailerIds = retailers
        .where((r) => r.repId == user.repId)
        .map((r) => r.id)
        .toSet();
    final async = ref.watch(firestoreOrdersProvider);
    final allOrders = async.valueOrNull ?? [];
    return allOrders.where((o) => assignedRetailerIds.contains(o.retailerId)).toList();
  }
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
  (ref) {
    final isFirebase = ref.watch(isFirebaseModeProvider);
    return UsersNotifier(isFirebase ? [] : List.of(DemoData.allUsers));
  },
);

final demoGroupsProvider =
    Provider<List<UserGroup>>((ref) => DemoData.groups);

final demoUserGroupMembersProvider =
    Provider<List<UserGroupMember>>((ref) => DemoData.userGroupMembers);

// ── Business Settings: Firestore in Firebase mode ──

final demoSettingsProvider = Provider<BusinessSettings>((ref) {
  final isFirebase = ref.watch(isFirebaseModeProvider);
  if (isFirebase) {
    final async = ref.watch(firestoreSettingsProvider);
    return async.valueOrNull ?? DemoData.settings;
  }
  return ref.watch(demoSettingsStateProvider);
});

final demoSettingsStateProvider =
    StateNotifierProvider<SettingsNotifier, BusinessSettings>(
  (ref) => SettingsNotifier(DemoData.settings),
);

class SettingsNotifier extends StateNotifier<BusinessSettings> {
  SettingsNotifier(BusinessSettings initial) : super(initial);

  void update({
    String? legalName,
    String? address,
    String? stateName,
    String? invoicePrefix,
    double? minOrderValue,
  }) {
    state = state.copyWith(
      legalName: legalName,
      address: address,
      state: stateName,
      invoicePrefix: invoicePrefix,
      minOrderValue: minOrderValue,
    );
  }
}

// ── Categories: Firestore in Firebase mode ──
final demoCategoriesProvider = Provider<List<Category>>((ref) {
  final isFirebase = ref.watch(isFirebaseModeProvider);
  if (isFirebase) {
    final async = ref.watch(firestoreCategoriesProvider);
    return async.valueOrNull ?? DemoData.categories;
  }
  return DemoData.categories;
});

// ── Products: Firestore in Firebase mode ──
final demoProductsProvider = Provider<List<Product>>((ref) {
  final isFirebase = ref.watch(isFirebaseModeProvider);
  if (isFirebase) {
    final async = ref.watch(firestoreProductsProvider);
    return async.valueOrNull ?? [];
  }
  return DemoData.products;
});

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

// ── Stock: Firestore in Firebase mode ──
final demoStockProvider = Provider<List<Stock>>((ref) {
  final isFirebase = ref.watch(isFirebaseModeProvider);
  if (isFirebase) {
    final async = ref.watch(firestoreStockProvider);
    return async.valueOrNull ?? DemoData.stock;
  }
  return DemoData.stock;
});

// ── Reps: Firestore in Firebase mode ──
final demoRepsProvider = Provider<List<Rep>>((ref) {
  final isFirebase = ref.watch(isFirebaseModeProvider);
  if (isFirebase) {
    final async = ref.watch(firestoreRepsProvider);
    return async.valueOrNull ?? [];
  }
  return DemoData.reps;
});

// ── Mutable Request Management Providers ──

final demoRequestsProvider =
    StateNotifierProvider<RequestsNotifier, List<ServiceRequest>>(
  (ref) {
    final isFirebase = ref.watch(isFirebaseModeProvider);
    return RequestsNotifier(isFirebase ? [] : List.of(DemoData.requests));
  },
);

class RequestsNotifier extends StateNotifier<List<ServiceRequest>> {
  RequestsNotifier(List<ServiceRequest> initial) : super(initial);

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
  (ref) {
    final isFirebase = ref.watch(isFirebaseModeProvider);
    return RitmsNotifier(isFirebase ? [] : List.of(DemoData.ritms));
  },
);

class RitmsNotifier extends StateNotifier<List<RequestedItem>> {
  RitmsNotifier(List<RequestedItem> initial) : super(initial);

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
  (ref) {
    final isFirebase = ref.watch(isFirebaseModeProvider);
    return SctasksNotifier(isFirebase ? [] : List.of(DemoData.sctasks));
  },
);

class SctasksNotifier extends StateNotifier<List<SCTask>> {
  SctasksNotifier(List<SCTask> initial) : super(initial);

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
  (ref) {
    final isFirebase = ref.watch(isFirebaseModeProvider);
    return ApprovalsNotifier(isFirebase ? [] : List.of(DemoData.approvals));
  },
);

class ApprovalsNotifier extends StateNotifier<List<Approval>> {
  ApprovalsNotifier(List<Approval> initial) : super(initial);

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
  UsersNotifier(List<AppUser> initial) : super(initial);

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

// ── Retailers: Firestore in Firebase mode ──

final demoRetailersProvider =
    Provider<List<Retailer>>((ref) {
  final isFirebase = ref.watch(isFirebaseModeProvider);
  if (isFirebase) {
    final async = ref.watch(firestoreRetailersProvider);
    return async.valueOrNull ?? [];
  }
  return ref.watch(demoRetailersStateProvider);
});

final demoRetailersStateProvider =
    StateNotifierProvider<RetailersNotifier, List<Retailer>>(
  (ref) {
    final isFirebase = ref.watch(isFirebaseModeProvider);
    return RetailersNotifier(isFirebase ? [] : List.of(DemoData.retailers));
  },
);

class RetailersNotifier extends StateNotifier<List<Retailer>> {
  RetailersNotifier(List<Retailer> initial) : super(initial);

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
  (ref) {
    final isFirebase = ref.watch(isFirebaseModeProvider);
    return NotificationsNotifier(isFirebase ? [] : List.of(DemoData.notifications));
  },
);

class NotificationsNotifier extends StateNotifier<List<AppNotification>> {
  NotificationsNotifier(List<AppNotification> initial) : super(initial);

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
  final isFirebase = ref.watch(isFirebaseModeProvider);
  if (isFirebase) {
    final async = ref.watch(firestoreUnreadCountProvider(userId));
    return async.valueOrNull ?? 0;
  }
  final notifications = ref.watch(demoNotificationsProvider);
  return notifications.where((n) => n.userId == userId && !n.read).length;
});

final demoUserNotificationsProvider = Provider.family<List<AppNotification>, String>((ref, userId) {
  final isFirebase = ref.watch(isFirebaseModeProvider);
  if (isFirebase) {
    final async = ref.watch(firestoreNotificationsProvider(userId));
    return async.valueOrNull ?? [];
  }
  final notifications = ref.watch(demoNotificationsProvider);
  return notifications.where((n) => n.userId == userId).toList();
});

// ── Registration Requests Provider ──

final demoRegistrationRequestsProvider =
    StateNotifierProvider<RegistrationRequestsNotifier, List<RegistrationRequest>>(
  (ref) {
    final isFirebase = ref.watch(isFirebaseModeProvider);
    return RegistrationRequestsNotifier(isFirebase ? [] : List.of(DemoData.registrationRequests));
  },
);

class RegistrationRequestsNotifier extends StateNotifier<List<RegistrationRequest>> {
  RegistrationRequestsNotifier(List<RegistrationRequest> initial) : super(initial);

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
