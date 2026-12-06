import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../routing/portal_route_constants.dart';

class NavModule {
  final String id;
  final String label;
  final String group;
  final IconData icon;
  final String route;

  const NavModule({
    required this.id,
    required this.label,
    required this.group,
    required this.icon,
    required this.route,
  });
}

class NavMenuGroup {
  final String id;
  final String label;
  final IconData icon;
  final List<NavModule> modules;

  const NavMenuGroup({
    required this.id,
    required this.label,
    required this.icon,
    required this.modules,
  });
}

class HistoryEntry {
  final String label;
  final String route;
  final DateTime visitedAt;
  final IconData icon;

  const HistoryEntry({
    required this.label,
    required this.route,
    required this.visitedAt,
    required this.icon,
  });
}

const appMenuGroups = <NavMenuGroup>[
  NavMenuGroup(
    id: 'home',
    label: 'Home',
    icon: Icons.home_outlined,
    modules: [
      NavModule(
        id: 'dashboard',
        label: 'Dashboard',
        group: 'Home',
        icon: Icons.dashboard_outlined,
        route: PortalRoutes.dashboard,
      ),
    ],
  ),
  NavMenuGroup(
    id: 'order_management',
    label: 'Order Management',
    icon: Icons.shopping_cart_outlined,
    modules: [
      NavModule(
        id: 'orders',
        label: 'All Orders',
        group: 'Order Management',
        icon: Icons.receipt_long_outlined,
        route: PortalRoutes.orders,
      ),
      NavModule(
        id: 'dispatch',
        label: 'Dispatch Queue',
        group: 'Order Management',
        icon: Icons.local_shipping_outlined,
        route: PortalRoutes.dispatch,
      ),
      NavModule(
        id: 'invoices',
        label: 'Invoices',
        group: 'Order Management',
        icon: Icons.description_outlined,
        route: PortalRoutes.invoices,
      ),
    ],
  ),
  NavMenuGroup(
    id: 'catalog',
    label: 'Catalog',
    icon: Icons.inventory_2_outlined,
    modules: [
      NavModule(
        id: 'products',
        label: 'Products',
        group: 'Catalog',
        icon: Icons.category_outlined,
        route: PortalRoutes.products,
      ),
      NavModule(
        id: 'categories',
        label: 'Categories',
        group: 'Catalog',
        icon: Icons.folder_outlined,
        route: PortalRoutes.categories,
      ),
      NavModule(
        id: 'price_history',
        label: 'Price List',
        group: 'Catalog',
        icon: Icons.price_change_outlined,
        route: PortalRoutes.priceHistory,
      ),
    ],
  ),
  NavMenuGroup(
    id: 'inventory',
    label: 'Inventory',
    icon: Icons.warehouse_outlined,
    modules: [
      NavModule(
        id: 'stock',
        label: 'Stock Levels',
        group: 'Inventory',
        icon: Icons.inventory_outlined,
        route: PortalRoutes.stock,
      ),
      NavModule(
        id: 'stock_movements',
        label: 'Stock Movements',
        group: 'Inventory',
        icon: Icons.swap_vert_outlined,
        route: PortalRoutes.stockMovements,
      ),
    ],
  ),
  NavMenuGroup(
    id: 'people',
    label: 'People',
    icon: Icons.people_outline,
    modules: [
      NavModule(
        id: 'retailers',
        label: 'Retailers',
        group: 'People',
        icon: Icons.store_outlined,
        route: PortalRoutes.retailers,
      ),
      NavModule(
        id: 'reps',
        label: 'Sales Reps',
        group: 'People',
        icon: Icons.badge_outlined,
        route: PortalRoutes.reps,
      ),
    ],
  ),
  NavMenuGroup(
    id: 'service_catalog',
    label: 'Service Catalog',
    icon: Icons.storefront_outlined,
    modules: [
      NavModule(
        id: 'catalog',
        label: 'Browse Catalog',
        group: 'Service Catalog',
        icon: Icons.storefront_outlined,
        route: PortalRoutes.catalog,
      ),
      NavModule(
        id: 'requests',
        label: 'Requests',
        group: 'Service Catalog',
        icon: Icons.receipt_long_outlined,
        route: PortalRoutes.requests,
      ),
      NavModule(
        id: 'ritms',
        label: 'Requested Items',
        group: 'Service Catalog',
        icon: Icons.assignment_outlined,
        route: PortalRoutes.ritms,
      ),
      NavModule(
        id: 'sctasks',
        label: 'Catalog Tasks',
        group: 'Service Catalog',
        icon: Icons.task_outlined,
        route: PortalRoutes.sctasks,
      ),
      NavModule(
        id: 'approvals',
        label: 'Approvals',
        group: 'Service Catalog',
        icon: Icons.approval_outlined,
        route: PortalRoutes.approvals,
      ),
    ],
  ),
  NavMenuGroup(
    id: 'user_admin',
    label: 'User Administration',
    icon: Icons.admin_panel_settings_outlined,
    modules: [
      NavModule(
        id: 'users',
        label: 'Users',
        group: 'User Administration',
        icon: Icons.person_outline,
        route: PortalRoutes.users,
      ),
      NavModule(
        id: 'groups',
        label: 'Groups',
        group: 'User Administration',
        icon: Icons.group_outlined,
        route: PortalRoutes.groups,
      ),
      NavModule(
        id: 'registrations',
        label: 'Registrations',
        group: 'User Administration',
        icon: Icons.person_add_outlined,
        route: PortalRoutes.registrations,
      ),
    ],
  ),
  NavMenuGroup(
    id: 'system',
    label: 'System',
    icon: Icons.settings_outlined,
    modules: [
      NavModule(
        id: 'settings',
        label: 'Settings',
        group: 'System',
        icon: Icons.tune_outlined,
        route: PortalRoutes.settings,
      ),
      NavModule(
        id: 'reports',
        label: 'Reports',
        group: 'System',
        icon: Icons.analytics_outlined,
        route: PortalRoutes.reports,
      ),
    ],
  ),
];

final allModules = appMenuGroups.expand((g) => g.modules).toList();

NavModule? moduleForRoute(String location) {
  for (final m in allModules) {
    if (location == m.route || location.startsWith('${m.route}/')) return m;
  }
  return null;
}

// --- Riverpod Providers ---

final navFilterProvider = StateProvider<String>((ref) => '');

final navCollapsedProvider = StateProvider<bool>((ref) => false);

final navSectionExpandedProvider =
    StateProvider.family<bool, String>((ref, sectionId) => true);

final navFavoritesProvider =
    StateNotifierProvider<_FavoritesNotifier, Set<String>>(
  (ref) => _FavoritesNotifier(),
);

class _FavoritesNotifier extends StateNotifier<Set<String>> {
  _FavoritesNotifier() : super({});

  void toggle(String moduleId) {
    if (state.contains(moduleId)) {
      state = {...state}..remove(moduleId);
    } else {
      state = {...state, moduleId};
    }
  }
}

final navHistoryProvider =
    StateNotifierProvider<_HistoryNotifier, List<HistoryEntry>>(
  (ref) => _HistoryNotifier(),
);

class _HistoryNotifier extends StateNotifier<List<HistoryEntry>> {
  _HistoryNotifier() : super([]);

  void recordVisit(String label, String route, IconData icon) {
    state = [
      HistoryEntry(
        label: label,
        route: route,
        visitedAt: DateTime.now(),
        icon: icon,
      ),
      ...state.where((e) => e.route != route),
    ].take(15).toList();
  }
}
