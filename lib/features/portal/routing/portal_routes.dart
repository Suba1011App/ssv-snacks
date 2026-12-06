import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../shell/snow_portal_shell.dart';
import '../dashboard/portal_dashboard.dart';
import '../tables/orders/order_list_view.dart';
import '../tables/orders/order_form_view.dart';
import '../tables/invoices/invoice_list_view.dart';
import '../tables/invoices/invoice_form_view.dart';
import '../tables/products/product_list_view.dart';
import '../tables/products/product_form_view.dart';
import '../tables/categories/category_list_view.dart';
import '../tables/categories/category_form_view.dart';
import '../tables/stock/stock_list_view.dart';
import '../tables/stock/stock_form_view.dart';
import '../tables/stock_movements/stock_movement_list_view.dart';
import '../tables/stock_movements/stock_movement_form_view.dart';
import '../tables/retailers/retailer_list_view.dart';
import '../tables/retailers/retailer_form_view.dart';
import '../tables/reps/rep_list_view.dart';
import '../tables/reps/rep_form_view.dart';
import '../tables/users/user_list_view.dart';
import '../tables/users/user_form_view.dart';
import '../tables/groups/group_list_view.dart';
import '../tables/groups/group_form_view.dart';
import '../tables/price_history/price_history_list_view.dart';
import '../tables/price_history/price_history_form_view.dart';
import '../tables/requests/request_list_view.dart';
import '../tables/requests/request_form_view.dart';
import '../tables/ritms/ritm_list_view.dart';
import '../tables/ritms/ritm_form_view.dart';
import '../tables/sctasks/sctask_list_view.dart';
import '../tables/sctasks/sctask_form_view.dart';
import '../catalog/service_catalog_view.dart';
import '../catalog/catalog_item_submit_view.dart';
import '../tables/approvals/approval_list_view.dart';
import '../tables/approvals/approval_form_view.dart';
import '../tables/settings/settings_form_view.dart';
import '../tables/registrations/registration_list_view.dart';
import '../dispatch/dispatch_queue_view.dart';
import '../reports/reports_view.dart';
import '../../notifications/notification_list_page.dart';
import 'portal_route_constants.dart';

Page<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (_, animation, __, child) {
      return FadeTransition(opacity: animation, child: child);
    },
    transitionDuration: const Duration(milliseconds: 150),
  );
}

final demoPortalRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: PortalRoutes.dashboard,
    debugLogDiagnostics: true,
    routes: [
      ShellRoute(
        builder: (_, __, child) => SnowPortalShell(child: child),
        routes: [
          // Dashboard
          GoRoute(
            path: PortalRoutes.dashboard,
            pageBuilder: (_, state) =>
                _fadePage(state, const PortalDashboard()),
          ),

          // Order Management
          GoRoute(
            path: PortalRoutes.orders,
            pageBuilder: (_, state) =>
                _fadePage(state, const OrderListView()),
          ),
          GoRoute(
            path: PortalRoutes.orderDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              OrderFormView(orderId: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: PortalRoutes.dispatch,
            pageBuilder: (_, state) =>
                _fadePage(state, const DispatchQueueView()),
          ),
          GoRoute(
            path: PortalRoutes.invoices,
            pageBuilder: (_, state) =>
                _fadePage(state, const InvoiceListView()),
          ),
          GoRoute(
            path: PortalRoutes.invoiceDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              InvoiceFormView(invoiceId: state.pathParameters['id']!),
            ),
          ),

          // Catalog
          GoRoute(
            path: PortalRoutes.products,
            pageBuilder: (_, state) =>
                _fadePage(state, const ProductListView()),
          ),
          GoRoute(
            path: PortalRoutes.productDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              ProductFormView(productId: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: PortalRoutes.categories,
            pageBuilder: (_, state) =>
                _fadePage(state, const CategoryListView()),
          ),
          GoRoute(
            path: PortalRoutes.categoryDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              CategoryFormView(categoryId: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: PortalRoutes.priceHistory,
            pageBuilder: (_, state) =>
                _fadePage(state, const PriceHistoryListView()),
          ),
          GoRoute(
            path: PortalRoutes.priceHistoryDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              PriceHistoryFormView(historyId: state.pathParameters['id']!),
            ),
          ),

          // Inventory
          GoRoute(
            path: PortalRoutes.stock,
            pageBuilder: (_, state) =>
                _fadePage(state, const StockListView()),
          ),
          GoRoute(
            path: PortalRoutes.stockDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              StockFormView(stockKey: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: PortalRoutes.stockMovements,
            pageBuilder: (_, state) =>
                _fadePage(state, const StockMovementListView()),
          ),
          GoRoute(
            path: PortalRoutes.stockMovementDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              StockMovementFormView(
                  movementId: state.pathParameters['id']!),
            ),
          ),

          // People
          GoRoute(
            path: PortalRoutes.retailers,
            pageBuilder: (_, state) =>
                _fadePage(state, const RetailerListView()),
          ),
          GoRoute(
            path: PortalRoutes.retailerDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              RetailerFormView(retailerId: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: PortalRoutes.reps,
            pageBuilder: (_, state) =>
                _fadePage(state, const RepListView()),
          ),
          GoRoute(
            path: PortalRoutes.repDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              RepFormView(repId: state.pathParameters['id']!),
            ),
          ),

          // User Administration
          GoRoute(
            path: PortalRoutes.users,
            pageBuilder: (_, state) =>
                _fadePage(state, const UserListView()),
          ),
          GoRoute(
            path: PortalRoutes.userDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              UserFormView(userId: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: PortalRoutes.groups,
            pageBuilder: (_, state) =>
                _fadePage(state, const GroupListView()),
          ),
          GoRoute(
            path: PortalRoutes.groupDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              GroupFormView(groupId: state.pathParameters['id']!),
            ),
          ),

          // Service Catalog
          GoRoute(
            path: PortalRoutes.catalog,
            pageBuilder: (_, state) =>
                _fadePage(state, const ServiceCatalogView()),
          ),
          GoRoute(
            path: PortalRoutes.catalogItemSubmit,
            pageBuilder: (_, state) => _fadePage(
              state,
              CatalogItemSubmitView(catalogItemId: state.pathParameters['id']!),
            ),
          ),

          // Request Management
          GoRoute(
            path: PortalRoutes.requests,
            pageBuilder: (_, state) =>
                _fadePage(state, const RequestListView()),
          ),
          GoRoute(
            path: PortalRoutes.requestDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              RequestFormView(requestId: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: PortalRoutes.ritms,
            pageBuilder: (_, state) =>
                _fadePage(state, const RitmListView()),
          ),
          GoRoute(
            path: PortalRoutes.ritmDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              RitmFormView(ritmId: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: PortalRoutes.sctasks,
            pageBuilder: (_, state) =>
                _fadePage(state, const SctaskListView()),
          ),
          GoRoute(
            path: PortalRoutes.sctaskDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              SctaskFormView(sctaskId: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: PortalRoutes.approvals,
            pageBuilder: (_, state) =>
                _fadePage(state, const ApprovalListView()),
          ),
          GoRoute(
            path: PortalRoutes.approvalDetail,
            pageBuilder: (_, state) => _fadePage(
              state,
              ApprovalFormView(approvalId: state.pathParameters['id']!),
            ),
          ),

          // Registration
          GoRoute(
            path: PortalRoutes.registrations,
            pageBuilder: (_, state) =>
                _fadePage(state, const RegistrationListView()),
          ),

          // Notifications
          GoRoute(
            path: PortalRoutes.notifications,
            pageBuilder: (_, state) =>
                _fadePage(state, const NotificationListPage(userId: 'uid_owner')),
          ),

          // System
          GoRoute(
            path: PortalRoutes.settings,
            pageBuilder: (_, state) =>
                _fadePage(state, const SettingsFormView()),
          ),
          GoRoute(
            path: PortalRoutes.reports,
            pageBuilder: (_, state) =>
                _fadePage(state, const ReportsView()),
          ),
        ],
      ),
    ],
  );
});
