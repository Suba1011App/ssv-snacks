import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_provider.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/retailer_model.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/auth/screens/waiting_approval_screen.dart';
import '../../features/catalog/screens/catalog_screen.dart';
import '../../features/cart/screens/cart_screen.dart';
import '../../features/orders/screens/orders_screen.dart';
import '../../features/orders/screens/order_detail_screen.dart';
import '../../features/admin/dashboard/screens/dashboard_screen.dart';
import '../../features/admin/orders/screens/admin_orders_screen.dart';
import '../../features/admin/products/screens/products_screen.dart';
import '../../features/admin/price_list/screens/price_list_screen.dart';
import '../../features/admin/stock/screens/stock_screen.dart';
import '../../features/admin/retailers/screens/retailers_screen.dart';
import '../../features/admin/reps/screens/reps_screen.dart';
import '../../features/admin/reports/screens/reports_screen.dart';
import '../../features/admin/settings/screens/settings_screen.dart';
import '../../features/admin/dispatch/screens/dispatch_screen.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const signup = '/signup';
  static const waitingApproval = '/waiting-approval';

  static const retailerHome = '/';
  static const catalog = '/catalog';
  static const cart = '/cart';
  static const orders = '/orders';
  static const orderDetail = '/orders/:id';
  static const profile = '/profile';

  static const repHome = '/rep';
  static const repRetailers = '/rep/retailers';
  static const repOrderFor = '/rep/order/:retailerId';
  static const repTodayOrders = '/rep/today';

  static const adminDashboard = '/admin';
  static const adminOrders = '/admin/orders';
  static const adminProducts = '/admin/products';
  static const adminPriceList = '/admin/price-list';
  static const adminStock = '/admin/stock';
  static const adminRetailers = '/admin/retailers';
  static const adminReps = '/admin/reps';
  static const adminReports = '/admin/reports';
  static const adminSettings = '/admin/settings';
  static const adminDispatch = '/admin/dispatch';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final userRole = ref.watch(userRoleProvider);
  final retailerStatus = ref.watch(retailerStatusProvider);

  return GoRouter(
    initialLocation: AppRoutes.login,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isLoading = authState.isLoading || userRole.isLoading;
      final isOnAuth = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.signup;

      if (isLoading) return null;

      if (!isLoggedIn) return isOnAuth ? null : AppRoutes.login;

      if (isOnAuth) {
        final role = userRole.valueOrNull;
        if (role == null) return AppRoutes.signup;
        return switch (role) {
          UserRole.owner => AppRoutes.adminDashboard,
          UserRole.rep => AppRoutes.repHome,
          UserRole.retailer => _retailerRedirect(retailerStatus.valueOrNull),
        };
      }

      if (userRole.valueOrNull == UserRole.retailer) {
        final status = retailerStatus.valueOrNull;
        if (status == RetailerStatus.pending &&
            state.matchedLocation != AppRoutes.waitingApproval) {
          return AppRoutes.waitingApproval;
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (_, __) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.waitingApproval,
        builder: (_, __) => const WaitingApprovalScreen(),
      ),

      // Retailer shell
      ShellRoute(
        builder: (_, state, child) => _RetailerShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.retailerHome,
            builder: (_, __) => const CatalogScreen(),
          ),
          GoRoute(
            path: AppRoutes.catalog,
            builder: (_, __) => const CatalogScreen(),
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (_, __) => const OrdersScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (_, __) => const CartScreen(),
      ),
      GoRoute(
        path: AppRoutes.orderDetail,
        builder: (_, state) => OrderDetailScreen(
          orderId: state.pathParameters['id']!,
        ),
      ),

      // Admin shell
      ShellRoute(
        builder: (_, state, child) =>
            _AdminShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: AppRoutes.adminDashboard,
            builder: (_, __) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminOrders,
            builder: (_, __) => const AdminOrdersScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminProducts,
            builder: (_, __) => const ProductsScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminPriceList,
            builder: (_, __) => const PriceListScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminStock,
            builder: (_, __) => const StockScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminRetailers,
            builder: (_, __) => const RetailersScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminReps,
            builder: (_, __) => const RepsScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminReports,
            builder: (_, __) => const ReportsScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminSettings,
            builder: (_, __) => const SettingsScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminDispatch,
            builder: (_, __) => const DispatchScreen(),
          ),
        ],
      ),
    ],
  );
});

String _retailerRedirect(RetailerStatus? status) {
  return switch (status) {
    RetailerStatus.pending => AppRoutes.waitingApproval,
    RetailerStatus.active => AppRoutes.retailerHome,
    _ => AppRoutes.waitingApproval,
  };
}

class _RetailerShell extends StatelessWidget {
  const _RetailerShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _retailerIndex(GoRouterState.of(context).matchedLocation),
        onDestinationSelected: (i) {
          final routes = [
            AppRoutes.retailerHome,
            AppRoutes.orders,
          ];
          context.go(routes[i]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Catalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
        ],
      ),
    );
  }

  static int _retailerIndex(String location) {
    if (location.startsWith('/orders')) return 1;
    return 0;
  }
}

class _AdminShell extends StatelessWidget {
  const _AdminShell({required this.location, required this.child});
  final String location;
  final Widget child;

  static const _items = <(String, IconData, IconData, String)>[
    (AppRoutes.adminDashboard, Icons.dashboard_outlined, Icons.dashboard, 'Dashboard'),
    (AppRoutes.adminOrders, Icons.receipt_long_outlined, Icons.receipt_long, 'Orders'),
    (AppRoutes.adminDispatch, Icons.local_shipping_outlined, Icons.local_shipping, 'Dispatch'),
    (AppRoutes.adminProducts, Icons.inventory_2_outlined, Icons.inventory_2, 'Products'),
    (AppRoutes.adminPriceList, Icons.price_change_outlined, Icons.price_change, 'Prices'),
    (AppRoutes.adminStock, Icons.warehouse_outlined, Icons.warehouse, 'Stock'),
    (AppRoutes.adminRetailers, Icons.store_outlined, Icons.store, 'Retailers'),
    (AppRoutes.adminReps, Icons.people_outlined, Icons.people, 'Reps'),
    (AppRoutes.adminReports, Icons.bar_chart_outlined, Icons.bar_chart, 'Reports'),
    (AppRoutes.adminSettings, Icons.settings_outlined, Icons.settings, 'Settings'),
  ];

  int get _selectedIndex {
    for (var i = 0; i < _items.length; i++) {
      if (location.startsWith(_items[i].$1)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 800;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: MediaQuery.sizeOf(context).width >= 1100,
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => context.go(_items[i].$1),
              destinations: [
                for (final item in _items)
                  NavigationRailDestination(
                    icon: Icon(item.$2),
                    selectedIcon: Icon(item.$3),
                    label: Text(item.$4),
                  ),
              ],
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      body: child,
      drawer: NavigationDrawer(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) {
          Navigator.pop(context);
          context.go(_items[i].$1);
        },
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(28, 16, 16, 10),
            child: Text(
              'Snacks Wholesale',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          const Divider(indent: 28, endIndent: 28),
          for (final item in _items)
            NavigationDrawerDestination(
              icon: Icon(item.$2),
              selectedIcon: Icon(item.$3),
              label: Text(item.$4),
            ),
        ],
      ),
    );
  }
}
