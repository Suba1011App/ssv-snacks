import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../constants/app_labels.dart';
import '../theme/app_theme.dart';
import '../firebase/firestore_service.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/order_model.dart';
import '../../shared/models/product_model.dart';
import '../../shared/models/retailer_model.dart';
import '../../shared/models/stock_model.dart';
import '../../shared/models/rep_model.dart';
import '../../shared/models/user_group_model.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/availability_badge.dart';
import '../../shared/widgets/quantity_stepper.dart';
import '../../shared/widgets/gst_breakup_card.dart';
import '../../shared/widgets/snow_table_view.dart';
import '../../shared/utils/gst_calculator.dart';
import '../../features/cart/providers/cart_providers.dart';
import '../../features/portal/routing/portal_routes.dart';
import '../../features/notifications/notification_list_page.dart';
import '../../features/profile/edit_profile_page.dart';
import '../../features/registration/registration_form_page.dart';
import '../../app.dart' show firestoreServiceProvider;
import 'demo_data.dart';
import 'demo_providers.dart';

final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');
final _dateFmtShort = DateFormat('dd MMM, hh:mm a');

void showAppHelpDialog(BuildContext context) {
  final theme = Theme.of(context);
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.support_agent, color: Color(0xFFFF6B35), size: 28),
          ),
          const SizedBox(width: 12),
          const Text('Need Help?'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('If you are unable to place an order or need any assistance, please contact us:', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 20),
          _HelpContact(name: 'Vellingiri', phone: '9442008648'),
          const SizedBox(height: 12),
          _HelpContact(name: 'Devi', phone: '6382199553'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time, size: 16, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Available Mon–Sat, 7 AM – 9 PM', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary)),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it')),
      ],
    ),
  );
}

class _HelpContact extends StatelessWidget {
  final String name;
  final String phone;
  const _HelpContact({required this.name, required this.phone});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFFFF6B35).withValues(alpha: 0.15),
            child: Text(name[0], style: const TextStyle(color: Color(0xFFFF6B35), fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.phone, size: 14, color: theme.colorScheme.primary),
                    const SizedBox(width: 4),
                    SelectableText(phone, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary)),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: IconButton(
                        icon: const Icon(Icons.copy, size: 14),
                        padding: EdgeInsets.zero,
                        tooltip: 'Copy number',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: phone));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Copied $phone'), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ROOT APP
// ═══════════════════════════════════════════════════════════

class DemoApp extends ConsumerWidget {
  final AppUser? firebaseUser;
  final VoidCallback? onSignOut;

  const DemoApp({super.key, this.firebaseUser, this.onSignOut});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    final isFirebaseMode = firebaseUser != null;

    if (isFirebaseMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final current = ref.read(demoRoleProvider);
        if (current != firebaseUser!.role) {
          ref.read(demoRoleProvider.notifier).state = firebaseUser!.role;
        }
        final currentOverride = ref.read(firebaseUserOverrideProvider);
        if (currentOverride != firebaseUser) {
          ref.read(firebaseUserOverrideProvider.notifier).state = firebaseUser;
        }
        if (onSignOut != null) {
          ref.read(signOutCallbackProvider.notifier).state = onSignOut;
        }
      });
    }

    final role = ref.watch(demoRoleProvider);

    // Owner role → ServiceNow-style web portal with GoRouter
    if (role == UserRole.owner) {
      if (isFirebaseMode) {
        return MaterialApp.router(
          title: AppLabels.appName,
          routerConfig: ref.watch(demoPortalRouterProvider),
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          debugShowCheckedModeBanner: false,
        );
      }
      return MaterialApp.router(
        title: AppLabels.appName,
        routerConfig: ref.watch(demoPortalRouterProvider),
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        debugShowCheckedModeBanner: false,
      );
    }

    // Retailer/Rep → mobile shell
    if (isFirebaseMode) {
      return MaterialApp(
        title: AppLabels.appName,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        debugShowCheckedModeBanner: false,
        home: _DemoShell(isFirebaseMode: true, onSignOut: onSignOut),
      );
    }
    return MaterialApp(
      title: AppLabels.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      debugShowCheckedModeBanner: false,
      home: const _DemoShell(),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SHELL — role-based navigation
// ═══════════════════════════════════════════════════════════

class _DemoShell extends ConsumerStatefulWidget {
  final bool isFirebaseMode;
  final VoidCallback? onSignOut;
  const _DemoShell({this.isFirebaseMode = false, this.onSignOut});
  @override
  ConsumerState<_DemoShell> createState() => _DemoShellState();
}

class _DemoShellState extends ConsumerState<_DemoShell> {
  int _tabIndex = 0;

  void _switchRole(UserRole role) {
    ref.read(demoRoleProvider.notifier).state = role;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(demoRoleProvider, (_, __) {
      setState(() => _tabIndex = 0);
    });
    final role = ref.watch(demoRoleProvider);

    return switch (role) {
      UserRole.retailer => _retailerShell(),
      UserRole.rep => _repShell(),
      UserRole.owner => _adminShell(),
    };
  }

  Widget _retailerShell() {
    const tabs = [
      _DemoRetailerHome(),
      _DemoCatalog(),
      _DemoCart(),
      _DemoOrders(forRep: false),
      _DemoProfile(),
    ];
    return Scaffold(
      body: SelectionArea(child: IndexedStack(index: _tabIndex, children: tabs)),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: AppLabels.navHome),
          BottomNavigationBarItem(icon: Icon(Icons.storefront_outlined), activeIcon: Icon(Icons.storefront), label: AppLabels.navCatalog),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), activeIcon: Icon(Icons.shopping_cart), label: AppLabels.navCart),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: AppLabels.navOrders),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: AppLabels.navProfile),
        ],
      ),
      floatingActionButton: _roleFab(),
    );
  }

  Widget _repShell() {
    const tabs = [
      _DemoRepHome(),
      _DemoRepRetailers(),
      _DemoOrders(forRep: true),
      _DemoProfile(),
    ];
    return Scaffold(
      body: SelectionArea(child: IndexedStack(index: _tabIndex, children: tabs)),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: AppLabels.navHome),
          BottomNavigationBarItem(icon: Icon(Icons.people_outline), activeIcon: Icon(Icons.people), label: AppLabels.navRetailers),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: AppLabels.navOrders),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: AppLabels.navProfile),
        ],
      ),
      floatingActionButton: _roleFab(),
    );
  }

  Widget _adminShell() {
    final isWide = MediaQuery.sizeOf(context).width >= 800;
    const labels = [AppLabels.navDashboard, AppLabels.navOrders, AppLabels.navProducts, AppLabels.navStock, AppLabels.navRetailers, AppLabels.navReps, 'Users', 'Groups', AppLabels.navDispatch, AppLabels.navReports, AppLabels.navSettings];
    const icons = [Icons.dashboard, Icons.receipt_long, Icons.inventory_2, Icons.warehouse, Icons.store, Icons.badge, Icons.people, Icons.group_work, Icons.local_shipping, Icons.bar_chart, Icons.settings];

    final pages = [
      _DemoAdminDashboard(onNavigateTab: (i) => setState(() => _tabIndex = i)),
      const _DemoOrders(forRep: false, isAdmin: true),
      const _DemoAdminProducts(),
      const _DemoAdminStock(),
      const _DemoAdminRetailers(),
      const _DemoAdminReps(),
      const _DemoAdminUsers(),
      const _DemoAdminGroups(),
      const _DemoAdminDispatch(),
      const _DemoAdminReports(),
      const _DemoAdminSettings(),
    ];

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _tabIndex,
              onDestinationSelected: (i) => setState(() => _tabIndex = i),
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _roleFab(mini: true),
              ),
              destinations: [
                for (int i = 0; i < labels.length; i++)
                  NavigationRailDestination(
                    icon: Icon(icons[i]),
                    label: Text(labels[i]),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: pages[_tabIndex]),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(labels[_tabIndex])),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(AppLabels.businessName, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(AppLabels.adminPanel, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            for (int i = 0; i < labels.length; i++)
              ListTile(
                leading: Icon(icons[i]),
                title: Text(labels[i]),
                selected: _tabIndex == i,
                onTap: () {
                  setState(() => _tabIndex = i);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
      body: pages[_tabIndex],
      floatingActionButton: _roleFab(),
    );
  }

  Widget _roleFab({bool mini = false}) {
    final role = ref.watch(demoRoleProvider);
    final label = switch (role) {
      UserRole.owner => AppLabels.roleOwner,
      UserRole.rep => AppLabels.roleRep,
      UserRole.retailer => AppLabels.roleRetailer,
    };
    final icon = switch (role) {
      UserRole.owner => Icons.admin_panel_settings,
      UserRole.rep => Icons.support_agent,
      UserRole.retailer => Icons.shopping_bag,
    };

    return FloatingActionButton.extended(
      heroTag: 'role_switcher',
      onPressed: () => _showRolePicker(),
      icon: Icon(icon),
      label: Text(label),
    );
  }

  void _showRolePicker() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(AppLabels.switchRole, style: Theme.of(context).textTheme.titleMedium),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag),
              title: const Text(AppLabels.roleRetailer),
              subtitle: const Text('Browse & order'),
              onTap: () { Navigator.pop(context); _switchRole(UserRole.retailer); },
            ),
            ListTile(
              leading: const Icon(Icons.support_agent),
              title: const Text(AppLabels.roleRep),
              subtitle: const Text('Manage retailers & book orders'),
              onTap: () { Navigator.pop(context); _switchRole(UserRole.rep); },
            ),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings),
              title: const Text(AppLabels.roleOwner),
              subtitle: const Text('Full admin panel'),
              onTap: () { Navigator.pop(context); _switchRole(UserRole.owner); },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  RETAILER HOME
// ═══════════════════════════════════════════════════════════

class _DemoRetailerHome extends ConsumerWidget {
  const _DemoRetailerHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(demoCurrentUserProvider);
    final orders = ref.watch(demoRetailerOrdersProvider);
    final recent = orders.take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLabels.navHome),
        actions: [
          IconButton(icon: const Icon(Icons.help_outline), tooltip: 'Help', onPressed: () => showAppHelpDialog(context)),
          IconButton(icon: const Icon(Icons.refresh), tooltip: 'Refresh', onPressed: () { ref.invalidate(demoRetailerOrdersProvider); }),
          _NotificationBell(userId: user.uid),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${AppLabels.welcomePrefix}, ${user.name}!',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Card(
            color: theme.colorScheme.primaryContainer,
            child: InkWell(
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reorder: coming soon')),
              ),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.replay_rounded, size: 32, color: theme.colorScheme.onPrimaryContainer),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppLabels.reorderLastOrder, style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(AppLabels.reorderHint, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.8))),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, size: 16, color: theme.colorScheme.onPrimaryContainer),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(AppLabels.recentOrders, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          if (recent.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.shopping_bag_outlined, size: 48, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(height: 12),
                    Text(AppLabels.noOrders, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            )
          else
            ...recent.map((order) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(order.orderNo, style: theme.textTheme.titleSmall),
                subtitle: Text('${order.items.length} ${AppLabels.orderItems} · ${AppLabels.currencySymbol}${order.totals.grandTotal.toStringAsFixed(0)}'),
                trailing: StatusBadge(status: order.status.name),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _DemoOrderDetail(order: order))),
              ),
            )),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  CATALOG
// ═══════════════════════════════════════════════════════════

class _DemoCatalog extends ConsumerWidget {
  const _DemoCatalog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(demoCategoriesProvider);
    final selectedCat = ref.watch(demoSelectedCategoryProvider);
    final products = ref.watch(demoFilteredProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppLabels.navCatalog),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: 'Refresh', onPressed: () { ref.invalidate(demoFilteredProductsProvider); }),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: (v) => ref.read(demoSearchQueryProvider.notifier).state = v,
              decoration: InputDecoration(
                hintText: AppLabels.searchProducts,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: const Text(AppLabels.allCategories),
                    selected: selectedCat == null,
                    onSelected: (_) => ref.read(demoSelectedCategoryProvider.notifier).state = null,
                  ),
                ),
                ...categories.map((cat) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(cat.name),
                    selected: selectedCat == cat.id,
                    onSelected: (_) => ref.read(demoSelectedCategoryProvider.notifier).state = selectedCat == cat.id ? null : cat.id,
                  ),
                )),
              ],
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? const Center(child: Text(AppLabels.noProductsFound))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    itemBuilder: (ctx, i) => _ProductCard(product: products[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends ConsumerWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(product.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600))),
                AvailabilityBadge(availability: product.availability),
              ],
            ),
            const SizedBox(height: 12),
            ...product.variants.map((v) => _VariantRow(product: product, variant: v)),
          ],
        ),
      ),
    );
  }
}

class _VariantRow extends ConsumerWidget {
  final Product product;
  final Variant variant;
  const _VariantRow({required this.product, required this.variant});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cartItems = ref.watch(cartProvider);
    final cartKey = '${product.id}_${variant.variantId}';
    final inCart = cartItems[cartKey];
    final isOutOfStock = product.availability == Availability.outOfStock;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)))),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(variant.packLabel, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text('${AppLabels.currencySymbol}${variant.price.toStringAsFixed(2)}${AppLabels.pricePerPacket}', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                Text('${AppLabels.mrp} ${AppLabels.currencySymbol}${variant.mrp.toStringAsFixed(2)}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          if (isOutOfStock)
            Chip(label: Text(AppLabels.outOfStock))
          else if (inCart == null)
            FilledButton.tonal(
              onPressed: () {
                ref.read(cartProvider.notifier).addItem(product: product, variant: variant, cartons: 0, packets: 1);
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green.shade300),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${product.name} – ${variant.packLabel}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              const Text('1 packet has been successfully added to your cart.'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    duration: const Duration(seconds: 3),
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.all(12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ));
              },
              child: const Text(AppLabels.addToCart),
            )
          else
            QuantityStepper(
              cartons: inCart.cartons,
              packets: inCart.packets,
              packetsPerCarton: variant.packetsPerCarton,
              onChanged: (c, p) {
                final newTotal = c * variant.packetsPerCarton + p;
                if (newTotal == 0) {
                  ref.read(cartProvider.notifier).removeItem(cartKey);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                      content: Text('${product.name} – ${variant.packLabel} removed from cart.'),
                      duration: const Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.all(12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ));
                } else {
                  ref.read(cartProvider.notifier).updateQuantity(cartKey, cartons: c, packets: p);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green.shade300),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${product.name} – ${variant.packLabel}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text('$newTotal packets in your cart.'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      duration: const Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.all(12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ));
                }
              },
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  CART
// ═══════════════════════════════════════════════════════════

class _DemoCart extends ConsumerWidget {
  const _DemoCart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cart = ref.watch(cartProvider);
    final breakup = ref.watch(cartGstBreakupProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppLabels.navCart),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: 'Refresh', onPressed: () { ref.invalidate(cartProvider); }),
        ],
      ),
      body: cart.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 64, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text(AppLabels.cartEmpty, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(AppLabels.cartEmptyHint, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...cart.values.map((item) {
                  final lineTotal = item.totalPackets * item.unitPrice;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${item.productName} ${item.packLabel}'.trim(), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 4),
                                    Text('${AppLabels.currencySymbol}${item.unitPrice.toStringAsFixed(2)} × ${item.totalPackets} = ${AppLabels.currencySymbol}${lineTotal.toStringAsFixed(2)}', style: theme.textTheme.bodySmall),
                                  ],
                                ),
                              ),
                              Text('${AppLabels.currencySymbol}${lineTotal.toStringAsFixed(2)}', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              QuantityStepper(
                                cartons: item.cartons,
                                packets: item.packets,
                                packetsPerCarton: item.packetsPerCarton,
                                onChanged: (c, p) {
                                  if (c == 0 && p == 0) {
                                    ref.read(cartProvider.notifier).removeItem(item.key);
                                  } else {
                                    ref.read(cartProvider.notifier).updateQuantity(item.key, cartons: c, packets: p);
                                  }
                                },
                              ),
                              IconButton(
                                icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                                onPressed: () => ref.read(cartProvider.notifier).removeItem(item.key),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                GstBreakupCard(
                  totals: OrderTotalsResult(
                    subtotal: breakup['subtotal'] ?? 0,
                    roundOff: breakup['roundOff'] ?? 0,
                    grandTotal: (breakup['grandTotal'] ?? 0).round(),
                  ),
                ),
                const SizedBox(height: 16),
                if ((breakup['grandTotal'] ?? 0) < ref.watch(demoSettingsProvider).minOrderValue)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      '${AppLabels.minOrderMessage}: ${AppLabels.currencySymbol}${ref.watch(demoSettingsProvider).minOrderValue.toStringAsFixed(0)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                      textAlign: TextAlign.center,
                    ),
                  ),
                _PlaceOrderButton(breakup: breakup),
                const SizedBox(height: 80),
              ],
            ),
    );
  }
}

class _PlaceOrderButton extends ConsumerStatefulWidget {
  final Map<String, double> breakup;
  const _PlaceOrderButton({required this.breakup});

  @override
  ConsumerState<_PlaceOrderButton> createState() => _PlaceOrderButtonState();
}

class _PlaceOrderButtonState extends ConsumerState<_PlaceOrderButton> {
  bool _placing = false;

  Future<void> _placeOrder() async {
    final isFirebase = ref.read(isFirebaseModeProvider);
    if (!isFirebase) {
      ref.read(cartProvider.notifier).clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed successfully!')));
      }
      return;
    }

    setState(() => _placing = true);
    try {
      final user = ref.read(demoCurrentUserProvider);
      final cart = ref.read(cartProvider);
      final breakup = widget.breakup;

      final retailers = ref.read(demoRetailersProvider);
      final retailer = retailers.where((r) => r.id == user.retailerId).firstOrNull;

      final items = cart.values.map((item) => OrderItem(
        productId: item.productId,
        variantId: item.variantId,
        name: '${item.productName} ${item.packLabel}',
        cartons: item.cartons,
        packets: item.packets,
        qty: item.totalPackets,
        unitPrice: item.unitPrice,
        lineTotal: item.totalPackets * item.unitPrice,
      )).toList();

      final totals = OrderTotals(
        subtotal: breakup['subtotal'] ?? 0,
        roundOff: breakup['roundOff'] ?? 0,
        grandTotal: breakup['grandTotal'] ?? 0,
      );

      await ref.read(firestoreServiceProvider).placeOrder(
        retailerId: user.retailerId ?? '',
        retailerSnapshot: {
          'shopName': retailer?.shopName ?? user.name,
          'ownerName': retailer?.ownerName ?? user.name,
          'phone': retailer?.phone ?? user.phone,
          'address': retailer?.address ?? '',
        },
        bookedBy: user.uid,
        items: items,
        totals: totals,
      );

      ref.read(cartProvider.notifier).clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order placed successfully! Owner has been notified.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to place order: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: _placing ? null : _placeOrder,
      icon: _placing
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : const Icon(Icons.check),
      label: Text('${AppLabels.placeOrder} · ${AppLabels.currencySymbol}${(widget.breakup['grandTotal'] ?? 0).toStringAsFixed(0)}'),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ORDERS LIST
// ═══════════════════════════════════════════════════════════

class _DemoOrders extends ConsumerWidget {
  final bool forRep;
  final bool isAdmin;
  const _DemoOrders({this.forRep = false, this.isAdmin = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    List<Order> orders;
    if (isAdmin) {
      orders = ref.watch(demoOrdersProvider);
    } else if (forRep) {
      orders = ref.watch(demoRepOrdersProvider);
    } else {
      orders = ref.watch(demoRetailerOrdersProvider);
    }

    return Scaffold(
      appBar: isAdmin ? null : AppBar(
        title: const Text(AppLabels.navOrders),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: 'Refresh', onPressed: () {
            if (forRep) { ref.invalidate(demoRepOrdersProvider); }
            else { ref.invalidate(demoRetailerOrdersProvider); }
          }),
        ],
      ),
      body: orders.isEmpty
          ? Center(child: Text(AppLabels.noOrders))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (ctx, i) {
                final order = orders[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Row(
                      children: [
                        Text(order.orderNo, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                        const Spacer(),
                        StatusBadge(status: order.status.name),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        if (isAdmin || forRep)
                          Text(order.retailerSnapshot['shopName'] ?? '', style: theme.textTheme.bodyMedium),
                        Text(
                          '${order.items.length} ${AppLabels.orderItems} · ${AppLabels.currencySymbol}${order.totals.grandTotal.toStringAsFixed(0)} · ${_dateFmtShort.format(order.createdAt)}',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _DemoOrderDetail(order: order))),
                  ),
                );
              },
            ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ORDER DETAIL
// ═══════════════════════════════════════════════════════════

class _DemoOrderDetail extends StatelessWidget {
  final Order order;
  const _DemoOrderDetail({required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(order.orderNo),
        actions: [StatusBadge(status: order.status.name)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLabels.roleRetailer, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(order.retailerSnapshot[AppLabels.shopName] ?? order.retailerSnapshot['shopName'] ?? '', style: theme.textTheme.bodyLarge),
                  Text(order.retailerSnapshot[AppLabels.ownerName] ?? order.retailerSnapshot['ownerName'] ?? ''),
                  Text(order.retailerSnapshot[AppLabels.address] ?? order.retailerSnapshot['address'] ?? '', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLabels.orderItems, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  ...order.items.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                              Text('${item.qtyDisplay} @ ${AppLabels.currencySymbol}${item.unitPrice.toStringAsFixed(2)}', style: theme.textTheme.bodySmall),
                              if (item.shortQty > 0)
                                Text('${AppLabels.shortQuantity}: ${item.shortQty} pkt', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                            ],
                          ),
                        ),
                        Text('${AppLabels.currencySymbol}${item.lineTotal.toStringAsFixed(2)}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          GstBreakupCard(
            totals: OrderTotalsResult(
              subtotal: order.totals.subtotal,
              roundOff: order.totals.roundOff,
              grandTotal: order.totals.grandTotal.round(),
            ),
          ),
          const SizedBox(height: 8),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLabels.timeline, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  ...order.statusHistory.reversed.map((change) {
                    final color = AppTheme.statusColor(change.status.name);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 12, height: 12,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(change.status.label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: color)),
                                Text(_dateFmt.format(change.at), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                                if (change.note != null)
                                  Text(change.note!, style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          if (order.cancelReason != null) ...[
            const SizedBox(height: 8),
            Card(
              color: theme.colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.cancel, color: theme.colorScheme.error),
                    const SizedBox(width: 12),
                    Expanded(child: Text('${AppLabels.statusCancelled}: ${order.cancelReason}', style: TextStyle(color: theme.colorScheme.onErrorContainer))),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  PROFILE
// ═══════════════════════════════════════════════════════════

class _DemoProfile extends ConsumerWidget {
  const _DemoProfile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(demoCurrentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppLabels.navProfile),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: 'Refresh', onPressed: () { ref.invalidate(demoCurrentUserProvider); }),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 24),
          CircleAvatar(
            radius: 48,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
              style: theme.textTheme.headlineLarge?.copyWith(color: theme.colorScheme.onPrimaryContainer),
            ),
          ),
          const SizedBox(height: 16),
          Text(user.name, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(user.phone, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              avatar: Icon(_roleIcon(user.role), size: 18),
              label: Text(user.role.name.toUpperCase()),
            ),
          ),
          const SizedBox(height: 32),
          const SizedBox(height: 16),
          FilledButton.tonal(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfilePage())),
            child: const Text('Edit Profile'),
          ),
          const SizedBox(height: 16),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person_add_outlined),
            title: const Text('New User Registration'),
            subtitle: const Text('Submit a new registration request'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistrationFormPage())),
          ),
          ListTile(leading: const Icon(Icons.language), title: const Text(AppLabels.language), trailing: const Text(AppLabels.english)),
          ListTile(
            leading: const Icon(Icons.dark_mode),
            title: const Text(AppLabels.darkMode),
            trailing: Switch(
              value: ref.watch(themeModeProvider) == ThemeMode.dark,
              onChanged: (on) => ref.read(themeModeProvider.notifier).state = on ? ThemeMode.dark : ThemeMode.light,
            ),
          ),
          ListTile(leading: const Icon(Icons.info_outline), title: const Text(AppLabels.appVersion), trailing: const Text(AppLabels.versionNumber)),
          ListTile(
            leading: Icon(Icons.logout, color: theme.colorScheme.error),
            title: Text(AppLabels.signOutButton, style: TextStyle(color: theme.colorScheme.error)),
            onTap: () {
              final signOut = ref.read(signOutCallbackProvider);
              if (signOut != null) {
                signOut();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sign out: available in live mode')));
              }
            },
          ),
        ],
      ),
    );
  }

  IconData _roleIcon(UserRole role) => switch (role) {
    UserRole.owner => Icons.admin_panel_settings,
    UserRole.rep => Icons.support_agent,
    UserRole.retailer => Icons.shopping_bag,
  };
}

// ═══════════════════════════════════════════════════════════
//  REP HOME
// ═══════════════════════════════════════════════════════════

class _DemoRepHome extends ConsumerWidget {
  const _DemoRepHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(demoCurrentUserProvider);
    final orders = ref.watch(demoRepOrdersProvider);
    final allRetailers = ref.watch(demoRetailersProvider);
    final assignedRetailers = allRetailers.where((r) => r.repId == user.repId).toList();
    final todayOrders = orders.where((o) => o.createdAt.isAfter(DateTime.now().subtract(const Duration(hours: 24)))).toList();
    final pendingOrders = orders.where((o) => o.status == OrderStatus.placed).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppLabels.navHome),
        actions: [
          IconButton(icon: const Icon(Icons.help_outline), tooltip: 'Help', onPressed: () => showAppHelpDialog(context)),
          IconButton(icon: const Icon(Icons.refresh), tooltip: 'Refresh', onPressed: () { ref.invalidate(demoRepOrdersProvider); }),
          _NotificationBell(userId: user.uid),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${AppLabels.helloPrefix}, ${user.name}!', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Row(
            children: [
              _StatCard(label: AppLabels.todayOrders, value: '${todayOrders.length}', icon: Icons.receipt_long, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              _StatCard(label: AppLabels.pendingOrders, value: '${pendingOrders.length}', icon: Icons.pending_actions, color: Colors.orange),
              const SizedBox(width: 12),
              _StatCard(label: AppLabels.navRetailers, value: '${assignedRetailers.length}', icon: Icons.store, color: Colors.teal),
            ],
          ),
          const SizedBox(height: 24),
          Text(AppLabels.recentOrders, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...orders.take(5).map((order) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Row(
                children: [
                  Text(order.orderNo, style: theme.textTheme.titleSmall),
                  const Spacer(),
                  StatusBadge(status: order.status.name),
                ],
              ),
              subtitle: Text('${order.retailerSnapshot['shopName']} · ${AppLabels.currencySymbol}${order.totals.grandTotal.toStringAsFixed(0)}'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _DemoOrderDetail(order: order))),
            ),
          )),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(height: 8),
                Text(value, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  REP RETAILERS
// ═══════════════════════════════════════════════════════════

class _DemoRepRetailers extends ConsumerWidget {
  const _DemoRepRetailers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(demoCurrentUserProvider);
    final allRetailers = ref.watch(demoRetailersProvider);
    final retailers = allRetailers.where((r) => r.repId == user.repId).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppLabels.myRetailers),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: 'Refresh', onPressed: () { ref.invalidate(demoCurrentUserProvider); }),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: retailers.length,
        itemBuilder: (ctx, i) {
          final r = retailers[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: r.status == RetailerStatus.active ? Colors.green.withValues(alpha: 0.15) : Colors.orange.withValues(alpha: 0.15),
                child: Icon(Icons.store, color: r.status == RetailerStatus.active ? Colors.green : Colors.orange),
              ),
              title: Text(r.shopName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text('${r.ownerName} · ${r.area}'),
              trailing: Chip(
                label: Text(r.status.name.toUpperCase(), style: const TextStyle(fontSize: 11)),
                backgroundColor: r.status == RetailerStatus.active ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ADMIN — Dashboard
// ═══════════════════════════════════════════════════════════

class _DemoAdminDashboard extends ConsumerWidget {
  const _DemoAdminDashboard({this.onNavigateTab});

  final void Function(int tabIndex)? onNavigateTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final orders = ref.watch(demoOrdersProvider);
    final retailers = ref.watch(demoRetailersProvider);
    final totalRevenue = orders.where((o) => o.status != OrderStatus.cancelled).fold(0.0, (sum, o) => sum + o.totals.grandTotal);
    final pending = orders.where((o) => o.status == OrderStatus.placed).length;
    final active = retailers.where((r) => r.status == RetailerStatus.active).length;

    return Scaffold(
      appBar: AppBar(title: const Text(AppLabels.navDashboard)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(AppLabels.businessName, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(AppLabels.adminPanel, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 24),
          Row(children: [
            _StatCard(label: AppLabels.totalOrders, value: '${orders.length}', icon: Icons.receipt_long, color: theme.colorScheme.primary, onTap: () => onNavigateTab?.call(1)),
            const SizedBox(width: 12),
            _StatCard(label: AppLabels.totalRevenue, value: '${AppLabels.currencySymbol}${(totalRevenue / 1000).toStringAsFixed(1)}K', icon: Icons.currency_rupee, color: Colors.green, onTap: () => onNavigateTab?.call(7)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _StatCard(label: AppLabels.pendingOrders, value: '$pending', icon: Icons.pending_actions, color: Colors.orange, onTap: () => onNavigateTab?.call(1)),
            const SizedBox(width: 12),
            _StatCard(label: AppLabels.activeRetailers, value: '$active', icon: Icons.store, color: Colors.teal, onTap: () => onNavigateTab?.call(4)),
          ]),
          const SizedBox(height: 24),
          Text(AppLabels.recentOrders, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...orders.take(5).map((order) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Row(
                children: [
                  Text(order.orderNo, style: theme.textTheme.titleSmall),
                  const Spacer(),
                  StatusBadge(status: order.status.name),
                ],
              ),
              subtitle: Text('${order.retailerSnapshot['shopName']} · ${order.items.length} ${AppLabels.orderItems} · ${AppLabels.currencySymbol}${order.totals.grandTotal.toStringAsFixed(0)}'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _DemoOrderDetail(order: order))),
            ),
          )),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ADMIN — Products
// ═══════════════════════════════════════════════════════════

class _DemoAdminProducts extends ConsumerWidget {
  const _DemoAdminProducts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(demoCategoriesProvider);
    final products = ref.watch(demoProductsProvider);
    final catMap = {for (final c in categories) c.id: c.name};

    return SnowTableView<Product>(
      title: AppLabels.navProducts,
      items: products,
      searchableText: (p) => '${p.name} ${catMap[p.categoryId] ?? ''} ${p.variants.map((v) => v.sku).join(' ')}',
      emptyMessage: 'No products found',
      columns: [
        SnowColumn(
          label: 'Product',
          cellBuilder: (p) => Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          sortKey: (p) => p.name,
          textValue: (p) => p.name,
        ),
        SnowColumn(
          label: 'Category',
          cellBuilder: (p) => Text(catMap[p.categoryId] ?? p.categoryId),
          sortKey: (p) => catMap[p.categoryId] ?? p.categoryId,
          textValue: (p) => catMap[p.categoryId] ?? p.categoryId,
        ),
        SnowColumn(
          label: 'Variants',
          cellBuilder: (p) => Text('${p.variants.length}'),
          sortKey: (p) => p.variants.length,
          numeric: true,
          textValue: (p) => '${p.variants.length}',
        ),
        SnowColumn(
          label: 'Availability',
          cellBuilder: (p) => AvailabilityBadge(availability: p.availability),
          sortKey: (p) => p.availability.name,
          textValue: (p) => p.availability.name,
        ),
        SnowColumn(
          label: 'Status',
          cellBuilder: (p) {
            return Chip(
              label: Text(p.active ? 'ACTIVE' : 'INACTIVE', style: TextStyle(fontSize: 11, color: p.active ? Colors.green : Colors.grey)),
              backgroundColor: (p.active ? Colors.green : Colors.grey).withValues(alpha: 0.1),
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            );
          },
          textValue: (p) => p.active ? 'Active' : 'Inactive',
        ),
      ],
      onRowTap: (product) {
        _showProductDetail(context, product, catMap[product.categoryId] ?? product.categoryId);
      },
    );
  }

  void _showProductDetail(BuildContext context, Product product, String category) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(24),
          children: [
            Text(product.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(category, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary)),
            const Divider(height: 24),
            _DetailRow(label: 'Product ID', value: product.id),
            _DetailRow(label: 'Category', value: category),
            _DetailRow(label: 'Availability', value: product.availability.name),
            _DetailRow(label: 'Status', value: product.active ? 'Active' : 'Inactive'),
            const SizedBox(height: 16),
            Text('Variants', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            for (final v in product.variants)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(v.packLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('SKU: ${v.sku} · Price: ${AppLabels.currencySymbol}${v.price} · MRP: ${AppLabels.currencySymbol}${v.mrp}'),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ADMIN — Stock
// ═══════════════════════════════════════════════════════════

class _StockRow {
  final String productName;
  final String variantLabel;
  final Stock stock;
  const _StockRow({required this.productName, required this.variantLabel, required this.stock});
}

class _DemoAdminStock extends ConsumerWidget {
  const _DemoAdminStock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stock = ref.watch(demoStockProvider);
    final products = ref.watch(demoProductsProvider);
    final stockMap = {for (final s in stock) s.stockKey: s};
    final rows = <_StockRow>[];
    for (final product in products) {
      for (final variant in product.variants) {
        final key = '${product.id}_${variant.variantId}';
        final stock = stockMap[key];
        if (stock != null) {
          rows.add(_StockRow(productName: product.name, variantLabel: variant.packLabel, stock: stock));
        }
      }
    }

    return SnowTableView<_StockRow>(
      title: AppLabels.navStock,
      items: rows,
      searchableText: (r) => '${r.productName} ${r.variantLabel}',
      emptyMessage: 'No stock records found',
      columns: [
        SnowColumn(
          label: AppLabels.productName,
          cellBuilder: (r) => Text(r.productName, style: const TextStyle(fontWeight: FontWeight.w600)),
          sortKey: (r) => r.productName,
          textValue: (r) => r.productName,
        ),
        SnowColumn(
          label: AppLabels.variant,
          cellBuilder: (r) => Text(r.variantLabel),
          sortKey: (r) => r.variantLabel,
          textValue: (r) => r.variantLabel,
        ),
        SnowColumn(
          label: AppLabels.onHand,
          cellBuilder: (r) => Text('${r.stock.onHand}'),
          sortKey: (r) => r.stock.onHand,
          numeric: true,
          textValue: (r) => '${r.stock.onHand}',
        ),
        SnowColumn(
          label: AppLabels.reserved,
          cellBuilder: (r) => Text('${r.stock.reserved}'),
          sortKey: (r) => r.stock.reserved,
          numeric: true,
          textValue: (r) => '${r.stock.reserved}',
        ),
        SnowColumn(
          label: AppLabels.available,
          cellBuilder: (r) {
            final s = r.stock;
            final statusColor = s.isOutOfStock ? Colors.red : s.isLowStock ? Colors.orange : Colors.green;
            return Text('${s.available}', style: TextStyle(fontWeight: FontWeight.bold, color: statusColor));
          },
          sortKey: (r) => r.stock.available,
          numeric: true,
          textValue: (r) => '${r.stock.available}',
        ),
        SnowColumn(
          label: AppLabels.stockStatus,
          cellBuilder: (r) {
            final s = r.stock;
            final statusColor = s.isOutOfStock ? Colors.red : s.isLowStock ? Colors.orange : Colors.green;
            final statusLabel = s.isOutOfStock ? AppLabels.outOfStock : s.isLowStock ? AppLabels.lowStock : 'OK';
            return Chip(
              label: Text(statusLabel, style: TextStyle(fontSize: 11, color: statusColor)),
              backgroundColor: statusColor.withValues(alpha: 0.1),
              side: BorderSide.none,
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            );
          },
          textValue: (r) => r.stock.isOutOfStock ? 'Out of Stock' : r.stock.isLowStock ? 'Low Stock' : 'OK',
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ADMIN — Retailers
// ═══════════════════════════════════════════════════════════

class _DemoAdminRetailers extends ConsumerWidget {
  const _DemoAdminRetailers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final retailers = ref.watch(demoRetailersProvider);
    final reps = ref.watch(demoRepsProvider);
    final repMap = {for (final r in reps) r.id: r.name};

    return SnowTableView<Retailer>(
      title: AppLabels.navRetailers,
      items: retailers,
      searchableText: (r) => '${r.shopName} ${r.ownerName} ${r.phone} ${r.area}',
      emptyMessage: 'No retailers found',
      columns: [
        SnowColumn(
          label: 'Shop Name',
          cellBuilder: (r) => Text(r.shopName, style: const TextStyle(fontWeight: FontWeight.w600)),
          sortKey: (r) => r.shopName,
          textValue: (r) => r.shopName,
        ),
        SnowColumn(
          label: 'Owner',
          cellBuilder: (r) => Text(r.ownerName),
          sortKey: (r) => r.ownerName,
          textValue: (r) => r.ownerName,
        ),
        SnowColumn(
          label: 'Phone',
          cellBuilder: (r) => Text(r.phone),
          textValue: (r) => r.phone,
        ),
        SnowColumn(
          label: 'Area',
          cellBuilder: (r) => Text('${r.area}, ${r.state}'),
          sortKey: (r) => r.area,
          textValue: (r) => '${r.area}, ${r.state}',
        ),
        SnowColumn(
          label: AppLabels.repName,
          cellBuilder: (r) => Text(repMap[r.repId] ?? r.repId),
          textValue: (r) => repMap[r.repId] ?? r.repId,
        ),
        SnowColumn(
          label: 'Status',
          cellBuilder: (r) {
            final statusColor = switch (r.status) {
              RetailerStatus.active => Colors.green,
              RetailerStatus.pending => Colors.orange,
              RetailerStatus.inactive => Colors.grey,
            };
            return Chip(
              label: Text(r.status.name.toUpperCase(), style: TextStyle(fontSize: 11, color: statusColor)),
              backgroundColor: statusColor.withValues(alpha: 0.1),
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            );
          },
          sortKey: (r) => r.status.name,
          textValue: (r) => r.status.name,
        ),
      ],
      onRowTap: (retailer) {
        _showRetailerDetail(context, retailer, repMap[retailer.repId] ?? retailer.repId);
      },
    );
  }

  void _showRetailerDetail(BuildContext context, Retailer retailer, String repName) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(24),
          children: [
            Text(retailer.shopName, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(retailer.ownerName, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const Divider(height: 24),
            _DetailRow(label: 'Retailer ID', value: retailer.id),
            _DetailRow(label: 'Owner', value: retailer.ownerName),
            _DetailRow(label: 'Phone', value: retailer.phone),
            _DetailRow(label: 'Address', value: retailer.address),
            _DetailRow(label: 'Area', value: '${retailer.area}, ${retailer.state}'),
            if (retailer.gstin != null) _DetailRow(label: 'GSTIN', value: retailer.gstin!),
            _DetailRow(label: 'Rep', value: repName),
            _DetailRow(label: 'Status', value: retailer.status.name),
            if (retailer.status == RetailerStatus.pending)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Row(
                  children: [
                    FilledButton.tonal(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Approved!')));
                      },
                      child: const Text(AppLabels.approve),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rejected')));
                      },
                      child: const Text(AppLabels.reject),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ADMIN — Reps
// ═══════════════════════════════════════════════════════════

class _DemoAdminReps extends ConsumerWidget {
  const _DemoAdminReps();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final retailers = ref.watch(demoRetailersProvider);
    return SnowTableView<Rep>(
      title: AppLabels.navReps,
      items: ref.watch(demoRepsProvider),
      searchableText: (r) => '${r.name} ${r.phone}',
      emptyMessage: 'No reps found',
      columns: [
        SnowColumn(
          label: 'Name',
          cellBuilder: (r) => Text(r.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          sortKey: (r) => r.name,
          textValue: (r) => r.name,
        ),
        SnowColumn(
          label: 'Phone',
          cellBuilder: (r) => Text(r.phone),
          textValue: (r) => r.phone,
        ),
        SnowColumn(
          label: 'Assigned Retailers',
          cellBuilder: (r) {
            final count = retailers.where((ret) => ret.repId == r.id).length;
            return Text('$count');
          },
          sortKey: (r) => retailers.where((ret) => ret.repId == r.id).length,
          numeric: true,
          textValue: (r) => '${retailers.where((ret) => ret.repId == r.id).length}',
        ),
        SnowColumn(
          label: 'Status',
          cellBuilder: (r) {
            return Chip(
              label: Text(r.active ? 'ACTIVE' : 'INACTIVE', style: TextStyle(fontSize: 11, color: r.active ? Colors.green : Colors.grey)),
              backgroundColor: (r.active ? Colors.green : Colors.grey).withValues(alpha: 0.1),
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            );
          },
          textValue: (r) => r.active ? 'Active' : 'Inactive',
        ),
      ],
      onRowTap: (rep) {
        _showRepDetail(context, rep, retailers);
      },
    );
  }

  void _showRepDetail(BuildContext context, Rep rep, List<Retailer> retailers) {
    final theme = Theme.of(context);
    final assignedRetailers = retailers.where((r) => r.repId == rep.id).toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        maxChildSize: 0.8,
        expand: false,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(24),
          children: [
            Text(rep.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const Divider(height: 24),
            _DetailRow(label: 'Rep ID', value: rep.id),
            _DetailRow(label: 'Phone', value: rep.phone),
            _DetailRow(label: 'Status', value: rep.active ? 'Active' : 'Inactive'),
            _DetailRow(label: 'Retailers', value: '${assignedRetailers.length}'),
            if (assignedRetailers.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Assigned Retailers', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              for (final r in assignedRetailers)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(r.shopName),
                  subtitle: Text('${r.ownerName} · ${r.area}'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ADMIN — Users (ServiceNow-style sys_user table)
// ═══════════════════════════════════════════════════════════

class _DemoAdminUsers extends ConsumerWidget {
  const _DemoAdminUsers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(demoAllUsersProvider);
    final groups = ref.watch(demoGroupsProvider);
    final members = ref.watch(demoUserGroupMembersProvider);
    final groupMap = {for (final g in groups) g.id: g.name};

    String userGroups(String uid) {
      final gids = members.where((m) => m.userId == uid).map((m) => m.groupId);
      return gids.map((id) => groupMap[id] ?? id).join(', ');
    }

    return SnowTableView<AppUser>(
      title: 'Users',
      items: users,
      searchableText: (u) => '${u.name} ${u.phone} ${u.role.name}',
      emptyMessage: 'No users found',
      columns: [
        SnowColumn(
          label: 'Name',
          cellBuilder: (u) => Text(u.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          sortKey: (u) => u.name,
          textValue: (u) => u.name,
        ),
        SnowColumn(
          label: 'Phone',
          cellBuilder: (u) => Text(u.phone),
          textValue: (u) => u.phone,
        ),
        SnowColumn(
          label: 'Role',
          cellBuilder: (u) {
            final color = switch (u.role) {
              UserRole.owner => Colors.purple,
              UserRole.rep => Colors.blue,
              UserRole.retailer => Colors.teal,
            };
            return Chip(
              label: Text(u.role.name.toUpperCase(), style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
              backgroundColor: color.withValues(alpha: 0.1),
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            );
          },
          sortKey: (u) => u.role.name,
          textValue: (u) => u.role.name,
        ),
        SnowColumn(
          label: 'Groups',
          cellBuilder: (u) => Text(userGroups(u.uid)),
          textValue: (u) => userGroups(u.uid),
        ),
        SnowColumn(
          label: 'Status',
          cellBuilder: (u) {
            final active = u.active;
            return Chip(
              label: Text(active ? 'ACTIVE' : 'INACTIVE', style: TextStyle(fontSize: 11, color: active ? Colors.green : Colors.grey)),
              backgroundColor: (active ? Colors.green : Colors.grey).withValues(alpha: 0.1),
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            );
          },
          textValue: (u) => u.active ? 'Active' : 'Inactive',
        ),
      ],
      onRowTap: (user) {
        _showUserDetail(context, user, userGroups(user.uid));
      },
    );
  }

  void _showUserDetail(BuildContext context, AppUser user, String groups) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(user.name[0].toUpperCase(), style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      Text(user.role.name.toUpperCase(), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary)),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            _DetailRow(label: 'User ID', value: user.uid),
            _DetailRow(label: 'Phone', value: user.phone),
            _DetailRow(label: 'Role', value: user.role.name),
            _DetailRow(label: 'Groups', value: groups),
            _DetailRow(label: 'Status', value: user.active ? 'Active' : 'Inactive'),
            if (user.repId != null) _DetailRow(label: 'Rep ID', value: user.repId!),
            if (user.retailerId != null) _DetailRow(label: 'Retailer ID', value: user.retailerId!),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ADMIN — Groups (ServiceNow-style sys_user_group table)
// ═══════════════════════════════════════════════════════════

class _DemoAdminGroups extends ConsumerWidget {
  const _DemoAdminGroups();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(demoGroupsProvider);
    final members = ref.watch(demoUserGroupMembersProvider);
    final allUsers = ref.watch(demoAllUsersProvider);
    final userMap = {for (final u in allUsers) u.uid: u.name};

    int memberCount(String groupId) {
      return members.where((m) => m.groupId == groupId).length;
    }

    String memberNames(String groupId) {
      return members
          .where((m) => m.groupId == groupId)
          .map((m) => userMap[m.userId] ?? m.userId)
          .join(', ');
    }

    return SnowTableView<UserGroup>(
      title: 'Groups',
      items: groups,
      searchableText: (g) => '${g.name} ${g.description} ${g.type}',
      emptyMessage: 'No groups found',
      columns: [
        SnowColumn(
          label: 'Group Name',
          cellBuilder: (g) => Text(g.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          sortKey: (g) => g.name,
          textValue: (g) => g.name,
        ),
        SnowColumn(
          label: 'Description',
          cellBuilder: (g) => Text(g.description),
          textValue: (g) => g.description,
        ),
        SnowColumn(
          label: 'Type',
          cellBuilder: (g) {
            final color = g.type == 'role' ? Colors.indigo : Colors.orange;
            return Chip(
              label: Text(g.type.toUpperCase(), style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
              backgroundColor: color.withValues(alpha: 0.1),
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            );
          },
          sortKey: (g) => g.type,
          textValue: (g) => g.type,
        ),
        SnowColumn(
          label: 'Members',
          cellBuilder: (g) => Text('${memberCount(g.id)}'),
          sortKey: (g) => memberCount(g.id),
          numeric: true,
          textValue: (g) => '${memberCount(g.id)}',
        ),
        SnowColumn(
          label: 'Status',
          cellBuilder: (g) {
            return Chip(
              label: Text(g.active ? 'ACTIVE' : 'INACTIVE', style: TextStyle(fontSize: 11, color: g.active ? Colors.green : Colors.grey)),
              backgroundColor: (g.active ? Colors.green : Colors.grey).withValues(alpha: 0.1),
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            );
          },
          textValue: (g) => g.active ? 'Active' : 'Inactive',
        ),
      ],
      onRowTap: (group) {
        _showGroupDetail(context, group, memberNames(group.id), memberCount(group.id));
      },
    );
  }

  void _showGroupDetail(BuildContext context, UserGroup group, String memberNames, int memberCount) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        maxChildSize: 0.8,
        expand: false,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(24),
          children: [
            Text(group.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(group.description, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const Divider(height: 32),
            _DetailRow(label: 'Group ID', value: group.id),
            _DetailRow(label: 'Type', value: group.type),
            _DetailRow(label: 'Status', value: group.active ? 'Active' : 'Inactive'),
            _DetailRow(label: 'Members ($memberCount)', value: memberNames.isEmpty ? 'None' : memberNames),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ADMIN — Dispatch
// ═══════════════════════════════════════════════════════════

class _DemoAdminDispatch extends ConsumerWidget {
  const _DemoAdminDispatch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final allOrders = ref.watch(demoOrdersProvider);
    final dispatchable = allOrders.where((o) => o.status == OrderStatus.confirmed || o.status == OrderStatus.packed).toList();

    return Scaffold(
      appBar: AppBar(title: const Text(AppLabels.navDispatch)),
      body: dispatchable.isEmpty
          ? Center(child: Text(AppLabels.noDispatchOrders))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: dispatchable.length,
              itemBuilder: (ctx, i) {
                final order = dispatchable[i];
                final nextAction = order.status == OrderStatus.confirmed ? AppLabels.markPacked : AppLabels.markDispatched;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(order.orderNo, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                            const Spacer(),
                            StatusBadge(status: order.status.name),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(order.retailerSnapshot['shopName'] ?? ''),
                        Text('${order.retailerSnapshot['address'] ?? ''} · ${order.items.length} ${AppLabels.orderItems} · ${AppLabels.currencySymbol}${order.totals.grandTotal.toStringAsFixed(0)}',
                            style: theme.textTheme.bodySmall),
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$nextAction done!'))),
                          child: Text(nextAction),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ADMIN — Reports (placeholder)
// ═══════════════════════════════════════════════════════════

class _DemoAdminReports extends StatelessWidget {
  const _DemoAdminReports();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(AppLabels.navReports)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bar_chart, size: 64, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(height: 16),
              Text(AppLabels.navReports, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Sales analytics, stock movement reports,\nand collection tracking will be available here.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ADMIN — Settings
// ═══════════════════════════════════════════════════════════

class _DemoAdminSettings extends ConsumerWidget {
  const _DemoAdminSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(demoSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppLabels.navSettings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLabels.businessDetails, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  _SettingsRow(label: AppLabels.legalName, value: s.legalName),
                  _SettingsRow(label: AppLabels.address, value: s.address),
                  _SettingsRow(label: AppLabels.state, value: s.state),
                  _SettingsRow(label: AppLabels.invoicePrefix, value: s.invoicePrefix),
                  _SettingsRow(label: AppLabels.minOrderValue, value: '${AppLabels.currencySymbol}${s.minOrderValue.toStringAsFixed(0)}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLabels.appSettings, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text(AppLabels.allowSelfRegistration),
                    subtitle: const Text(AppLabels.selfRegistrationHint),
                    value: false,
                    onChanged: (_) {},
                  ),
                  SwitchListTile(
                    title: const Text(AppLabels.autoConfirmOrders),
                    subtitle: const Text(AppLabels.autoConfirmHint),
                    value: false,
                    onChanged: (_) {},
                  ),
                  SwitchListTile(
                    title: const Text(AppLabels.lowStockAlerts),
                    subtitle: const Text(AppLabels.lowStockAlertsHint),
                    value: true,
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  NOTIFICATION BELL (badge + tap)
// ═══════════════════════════════════════════════════════════

class _NotificationBell extends ConsumerWidget {
  final String userId;
  const _NotificationBell({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(demoUnreadCountProvider(userId));

    return IconButton(
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: const Icon(Icons.notifications_outlined),
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => NotificationListPage(userId: userId)),
        );
      },
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final String label;
  final String value;
  const _SettingsRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
