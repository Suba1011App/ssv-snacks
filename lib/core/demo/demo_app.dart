import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/order_model.dart';
import '../../shared/models/product_model.dart';
import '../../shared/models/retailer_model.dart';
import '../../shared/models/stock_model.dart';
import '../../shared/models/business_settings_model.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/availability_badge.dart';
import '../../shared/widgets/quantity_stepper.dart';
import '../../shared/widgets/gst_breakup_card.dart';
import '../../shared/utils/gst_calculator.dart';
import '../../features/cart/providers/cart_providers.dart';
import 'demo_data.dart';
import 'demo_providers.dart';

final _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');
final _dateFmtShort = DateFormat('dd MMM, hh:mm a');

// ═══════════════════════════════════════════════════════════
//  ROOT APP
// ═══════════════════════════════════════════════════════════

class DemoApp extends ConsumerWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Snacks Wholesale — Demo',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
      home: const _DemoShell(),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SHELL — role-based navigation
// ═══════════════════════════════════════════════════════════

class _DemoShell extends ConsumerStatefulWidget {
  const _DemoShell();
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

  // ── Retailer shell ──
  Widget _retailerShell() {
    const tabs = [
      _DemoRetailerHome(),
      _DemoCatalog(),
      _DemoCart(),
      _DemoOrders(forRep: false),
      _DemoProfile(),
    ];
    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.storefront_outlined), activeIcon: Icon(Icons.storefront), label: 'Catalog'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), activeIcon: Icon(Icons.shopping_cart), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      floatingActionButton: _roleFab(),
    );
  }

  // ── Rep shell ──
  Widget _repShell() {
    const tabs = [
      _DemoRepHome(),
      _DemoRepRetailers(),
      _DemoOrders(forRep: true),
      _DemoProfile(),
    ];
    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.people_outline), activeIcon: Icon(Icons.people), label: 'Retailers'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      floatingActionButton: _roleFab(),
    );
  }

  // ── Admin shell ──
  Widget _adminShell() {
    final isWide = MediaQuery.sizeOf(context).width >= 800;
    const labels = ['Dashboard', 'Orders', 'Products', 'Stock', 'Retailers', 'Reps', 'Dispatch', 'Reports', 'Settings'];
    const icons = [Icons.dashboard, Icons.receipt_long, Icons.inventory_2, Icons.warehouse, Icons.store, Icons.badge, Icons.local_shipping, Icons.bar_chart, Icons.settings];

    final pages = [
      const _DemoAdminDashboard(),
      const _DemoOrders(forRep: false, isAdmin: true),
      const _DemoAdminProducts(),
      const _DemoAdminStock(),
      const _DemoAdminRetailers(),
      const _DemoAdminReps(),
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
                  Text('Sri Balaji Snacks', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text('Admin Panel', style: Theme.of(context).textTheme.bodyMedium),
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
      UserRole.owner => 'Owner',
      UserRole.rep => 'Rep',
      UserRole.retailer => 'Retailer',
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
              child: Text('Switch Role', style: Theme.of(context).textTheme.titleMedium),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag),
              title: const Text('Retailer'),
              subtitle: const Text('Lakshmi Stores — browse & order'),
              onTap: () { Navigator.pop(context); _switchRole(UserRole.retailer); },
            ),
            ListTile(
              leading: const Icon(Icons.support_agent),
              title: const Text('Sales Rep'),
              subtitle: const Text('Ravi Kumar — manage retailers & book orders'),
              onTap: () { Navigator.pop(context); _switchRole(UserRole.rep); },
            ),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings),
              title: const Text('Owner / Admin'),
              subtitle: const Text('Balaji — full admin panel'),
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
        title: const Text('Home'),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Welcome, ${user.name}!',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Card(
            color: theme.colorScheme.primaryContainer,
            child: InkWell(
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reorder: coming soon in live mode')),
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
                          Text('Reorder Last Order', style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text("Copy your last order into the cart at today's prices", style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.8))),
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
          Text('Recent Orders', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          if (recent.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.shopping_bag_outlined, size: 48, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(height: 12),
                    Text('No orders yet', style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            )
          else
            ...recent.map((order) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(order.orderNo, style: theme.textTheme.titleSmall),
                subtitle: Text('${order.items.length} items · ₹${order.totals.grandTotal.toStringAsFixed(0)}'),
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
        title: const Text('Catalog'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: (v) => ref.read(demoSearchQueryProvider.notifier).state = v,
              decoration: InputDecoration(
                hintText: 'Search products...',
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
                    label: const Text('All'),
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
                ? const Center(child: Text('No products found'))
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
                Row(children: [
                  Text('₹${variant.price.toStringAsFixed(2)}/pkt', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                  const SizedBox(width: 8),
                  Text('₹${(variant.price * variant.packetsPerCarton).toStringAsFixed(2)}/ctn', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ]),
                Text('MRP ₹${variant.mrp.toStringAsFixed(2)} · ${variant.packetsPerCarton} pkt/ctn', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          if (isOutOfStock)
            const Chip(label: Text('Out of stock'))
          else if (inCart == null)
            FilledButton.tonal(
              onPressed: () => ref.read(cartProvider.notifier).addItem(product: product, variant: variant, cartons: 0, packets: 1),
              child: const Text('Add'),
            )
          else
            QuantityStepper(
              cartons: inCart.cartons,
              packets: inCart.packets,
              packetsPerCarton: variant.packetsPerCarton,
              onChanged: (c, p) {
                if (c == 0 && p == 0) {
                  ref.read(cartProvider.notifier).removeItem(cartKey);
                } else {
                  ref.read(cartProvider.notifier).updateQuantity(cartKey, cartons: c, packets: p);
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
      appBar: AppBar(title: const Text('Cart')),
      body: cart.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 64, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text('Your cart is empty', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('Browse the catalog to add products', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...cart.values.map((item) {
                  final line = GstCalculator.calculateLineItem(qty: item.totalPackets, unitPrice: item.unitPrice, gstRate: item.gstRate);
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
                                    Text('₹${item.unitPrice.toStringAsFixed(2)} × ${item.totalPackets} = ${GstCalculator.formatCurrency(line.taxable)}', style: theme.textTheme.bodySmall),
                                    Text('+ GST ${item.gstRate}%: ${GstCalculator.formatCurrency(line.cgst + line.sgst)}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                                  ],
                                ),
                              ),
                              Text(GstCalculator.formatCurrency(line.lineTotal), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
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
                    taxable: breakup['taxable'] ?? 0,
                    cgst: breakup['cgst'] ?? 0,
                    sgst: breakup['sgst'] ?? 0,
                    igst: 0,
                    roundOff: breakup['roundOff'] ?? 0,
                    grandTotal: (breakup['grandTotal'] ?? 0).round(),
                  ),
                ),
                const SizedBox(height: 16),
                if ((breakup['grandTotal'] ?? 0) < DemoData.settings.minOrderValue)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Minimum order value: ₹${DemoData.settings.minOrderValue.toStringAsFixed(0)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                      textAlign: TextAlign.center,
                    ),
                  ),
                FilledButton.icon(
                  onPressed: () {
                    ref.read(cartProvider.notifier).clear();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed successfully! (Demo mode)')));
                  },
                  icon: const Icon(Icons.check),
                  label: Text('Place Order · ₹${(breakup['grandTotal'] ?? 0).toStringAsFixed(0)}'),
                ),
                const SizedBox(height: 80),
              ],
            ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ORDERS LIST (shared by retailer, rep, admin)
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
      appBar: isAdmin ? null : AppBar(title: const Text('Orders')),
      body: orders.isEmpty
          ? const Center(child: Text('No orders'))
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
                          '${order.items.length} items · ₹${order.totals.grandTotal.toStringAsFixed(0)} · ${_dateFmtShort.format(order.createdAt)}',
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
          // Retailer info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Retailer', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(order.retailerSnapshot['shopName'] ?? '', style: theme.textTheme.bodyLarge),
                  Text(order.retailerSnapshot['ownerName'] ?? ''),
                  Text(order.retailerSnapshot['address'] ?? '', style: theme.textTheme.bodySmall),
                  if (order.retailerSnapshot['gstin'] != null)
                    Text('GSTIN: ${order.retailerSnapshot['gstin']}', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Order items
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Items', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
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
                              Text('${item.qtyDisplay} @ ₹${item.unitPrice.toStringAsFixed(2)}', style: theme.textTheme.bodySmall),
                              Text('HSN: ${item.hsn} · GST: ${item.gstRate}%', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                              if (item.shortQty > 0)
                                Text('Short: ${item.shortQty} pkt', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                            ],
                          ),
                        ),
                        Text('₹${item.lineTotal.toStringAsFixed(2)}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // GST Breakup
          GstBreakupCard(
            totals: OrderTotalsResult(
              taxable: order.totals.taxable,
              cgst: order.totals.cgst,
              sgst: order.totals.sgst,
              igst: order.totals.igst,
              roundOff: order.totals.roundOff,
              grandTotal: order.totals.grandTotal.round(),
            ),
          ),
          const SizedBox(height: 8),

          // Timeline
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Timeline', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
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
                    Expanded(child: Text('Cancelled: ${order.cancelReason}', style: TextStyle(color: theme.colorScheme.onErrorContainer))),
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
      appBar: AppBar(title: const Text('Profile')),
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
          const Divider(),
          ListTile(leading: const Icon(Icons.language), title: const Text('Language'), trailing: const Text('English')),
          ListTile(leading: const Icon(Icons.dark_mode), title: const Text('Dark Mode'), trailing: Switch(value: false, onChanged: (_) {})),
          ListTile(leading: const Icon(Icons.info_outline), title: const Text('App Version'), trailing: const Text('1.0.0-demo')),
          ListTile(
            leading: Icon(Icons.logout, color: theme.colorScheme.error),
            title: Text('Sign Out', style: TextStyle(color: theme.colorScheme.error)),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sign out: available in live mode'))),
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
    final assignedRetailers = DemoData.retailers.where((r) => r.repId == user.repId).toList();
    final todayOrders = orders.where((o) => o.createdAt.isAfter(DateTime.now().subtract(const Duration(hours: 24)))).toList();
    final pendingOrders = orders.where((o) => o.status == OrderStatus.placed).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {})],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Hello, ${user.name}!', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Row(
            children: [
              _StatCard(label: "Today's Orders", value: '${todayOrders.length}', icon: Icons.receipt_long, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              _StatCard(label: 'Pending', value: '${pendingOrders.length}', icon: Icons.pending_actions, color: Colors.orange),
              const SizedBox(width: 12),
              _StatCard(label: 'Retailers', value: '${assignedRetailers.length}', icon: Icons.store, color: Colors.teal),
            ],
          ),
          const SizedBox(height: 24),
          Text('Recent Orders', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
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
              subtitle: Text('${order.retailerSnapshot['shopName']} · ₹${order.totals.grandTotal.toStringAsFixed(0)}'),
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
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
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
    final retailers = DemoData.retailers.where((r) => r.repId == user.repId).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Retailers')),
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

class _DemoAdminDashboard extends StatelessWidget {
  const _DemoAdminDashboard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final orders = DemoData.orders;
    final totalRevenue = orders.where((o) => o.status != OrderStatus.cancelled).fold(0.0, (sum, o) => sum + o.totals.grandTotal);
    final pending = orders.where((o) => o.status == OrderStatus.placed).length;
    final active = DemoData.retailers.where((r) => r.status == RetailerStatus.active).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Sri Balaji Snacks', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Admin Dashboard', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 24),
          Row(children: [
            _StatCard(label: 'Total Orders', value: '${orders.length}', icon: Icons.receipt_long, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            _StatCard(label: 'Revenue', value: '₹${(totalRevenue / 1000).toStringAsFixed(1)}K', icon: Icons.currency_rupee, color: Colors.green),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _StatCard(label: 'Pending', value: '$pending', icon: Icons.pending_actions, color: Colors.orange),
            const SizedBox(width: 12),
            _StatCard(label: 'Retailers', value: '$active', icon: Icons.store, color: Colors.teal),
          ]),
          const SizedBox(height: 24),
          Text('Recent Orders', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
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
              subtitle: Text('${order.retailerSnapshot['shopName']} · ${order.items.length} items · ₹${order.totals.grandTotal.toStringAsFixed(0)}'),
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

class _DemoAdminProducts extends StatelessWidget {
  const _DemoAdminProducts();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final productsByCategory = <String, List<Product>>{};
    for (final p in DemoData.products) {
      productsByCategory.putIfAbsent(p.categoryId, () => []).add(p);
    }
    final catMap = {for (final c in DemoData.categories) c.id: c.name};

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final entry in productsByCategory.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: Text(catMap[entry.key] ?? entry.key, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            ),
            ...entry.value.map((p) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ExpansionTile(
                leading: AvailabilityBadge(availability: p.availability),
                title: Text(p.name),
                subtitle: Text('HSN: ${p.hsn} · GST: ${p.gstRate}%'),
                children: [
                  for (final v in p.variants)
                    ListTile(
                      dense: true,
                      title: Text('${v.packLabel} (${v.sku})'),
                      subtitle: Text('Price: ₹${v.price} · MRP: ₹${v.mrp} · ${v.packetsPerCarton} pkt/ctn'),
                    ),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ADMIN — Stock
// ═══════════════════════════════════════════════════════════

class _DemoAdminStock extends StatelessWidget {
  const _DemoAdminStock();

  @override
  Widget build(BuildContext context) {
    final stockMap = {for (final s in DemoData.stock) s.stockKey: s};

    final rows = <({String productName, String variantLabel, Stock stock})>[];
    for (final product in DemoData.products) {
      for (final variant in product.variants) {
        final key = '${product.id}_${variant.variantId}';
        final stock = stockMap[key];
        if (stock != null) {
          rows.add((productName: product.name, variantLabel: variant.packLabel, stock: stock));
        }
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Stock')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Product')),
              DataColumn(label: Text('Variant')),
              DataColumn(label: Text('On Hand'), numeric: true),
              DataColumn(label: Text('Reserved'), numeric: true),
              DataColumn(label: Text('Available'), numeric: true),
              DataColumn(label: Text('Status')),
            ],
            rows: rows.map((r) {
              final s = r.stock;
              final statusColor = s.isOutOfStock ? Colors.red : s.isLowStock ? Colors.orange : Colors.green;
              final statusLabel = s.isOutOfStock ? 'Out' : s.isLowStock ? 'Low' : 'OK';

              return DataRow(cells: [
                DataCell(Text(r.productName)),
                DataCell(Text(r.variantLabel)),
                DataCell(Text('${s.onHand}')),
                DataCell(Text('${s.reserved}')),
                DataCell(Text('${s.available}', style: TextStyle(fontWeight: FontWeight.bold, color: statusColor))),
                DataCell(Chip(
                  label: Text(statusLabel, style: TextStyle(fontSize: 11, color: statusColor)),
                  backgroundColor: statusColor.withValues(alpha: 0.1),
                  side: BorderSide.none,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                )),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ADMIN — Retailers
// ═══════════════════════════════════════════════════════════

class _DemoAdminRetailers extends StatelessWidget {
  const _DemoAdminRetailers();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final repMap = {for (final r in DemoData.reps) r.id: r.name};

    return Scaffold(
      appBar: AppBar(title: const Text('Retailers')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: DemoData.retailers.length,
        itemBuilder: (ctx, i) {
          final r = DemoData.retailers[i];
          final isPending = r.status == RetailerStatus.pending;
          final statusColor = switch (r.status) {
            RetailerStatus.active => Colors.green,
            RetailerStatus.pending => Colors.orange,
            RetailerStatus.inactive => Colors.grey,
          };

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(r.shopName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600))),
                      Chip(
                        label: Text(r.status.name.toUpperCase(), style: TextStyle(fontSize: 11, color: statusColor)),
                        backgroundColor: statusColor.withValues(alpha: 0.1),
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  Text('${r.ownerName} · ${r.phone}'),
                  Text('${r.area}, ${r.state}', style: theme.textTheme.bodySmall),
                  Text('Rep: ${repMap[r.repId] ?? r.repId}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  if (r.gstin != null)
                    Text('GSTIN: ${r.gstin}', style: theme.textTheme.bodySmall),
                  if (isPending)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          FilledButton.tonal(
                            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Approved! (Demo mode)'))),
                            child: const Text('Approve'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rejected (Demo mode)'))),
                            child: const Text('Reject'),
                          ),
                        ],
                      ),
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
//  ADMIN — Reps
// ═══════════════════════════════════════════════════════════

class _DemoAdminReps extends StatelessWidget {
  const _DemoAdminReps();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Sales Reps')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: DemoData.reps.length,
        itemBuilder: (ctx, i) {
          final rep = DemoData.reps[i];
          final assignedCount = DemoData.retailers.where((r) => r.repId == rep.id).length;

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(rep.name[0], style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
              ),
              title: Text(rep.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text('${rep.phone} · $assignedCount retailers assigned'),
              trailing: Chip(
                label: Text(rep.active ? 'ACTIVE' : 'INACTIVE', style: TextStyle(fontSize: 11, color: rep.active ? Colors.green : Colors.grey)),
                backgroundColor: (rep.active ? Colors.green : Colors.grey).withValues(alpha: 0.1),
                side: BorderSide.none,
                visualDensity: VisualDensity.compact,
              ),
            ),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  ADMIN — Dispatch
// ═══════════════════════════════════════════════════════════

class _DemoAdminDispatch extends StatelessWidget {
  const _DemoAdminDispatch();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dispatchable = DemoData.orders.where((o) => o.status == OrderStatus.confirmed || o.status == OrderStatus.packed).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Dispatch')),
      body: dispatchable.isEmpty
          ? const Center(child: Text('No orders ready for dispatch'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: dispatchable.length,
              itemBuilder: (ctx, i) {
                final order = dispatchable[i];
                final nextAction = order.status == OrderStatus.confirmed ? 'Mark Packed' : 'Mark Dispatched';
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
                        Text('${order.retailerSnapshot['address'] ?? ''} · ${order.items.length} items · ₹${order.totals.grandTotal.toStringAsFixed(0)}',
                            style: theme.textTheme.bodySmall),
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$nextAction done! (Demo mode)'))),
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
      appBar: AppBar(title: const Text('Reports')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bar_chart, size: 64, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(height: 16),
              Text('Reports', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Sales analytics, GST summaries, stock movement reports,\nand collection tracking will be available here.',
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

class _DemoAdminSettings extends StatelessWidget {
  const _DemoAdminSettings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = DemoData.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Business Details', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  _SettingsRow(label: 'Legal Name', value: s.legalName),
                  _SettingsRow(label: 'GSTIN', value: s.gstin),
                  _SettingsRow(label: 'Address', value: s.address),
                  _SettingsRow(label: 'State', value: s.state),
                  _SettingsRow(label: 'Invoice Prefix', value: s.invoicePrefix),
                  _SettingsRow(label: 'Min Order Value', value: '₹${s.minOrderValue.toStringAsFixed(0)}'),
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
                  Text('App Settings', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Allow self-registration'),
                    subtitle: const Text('Let retailers sign up without approval'),
                    value: false,
                    onChanged: (_) {},
                  ),
                  SwitchListTile(
                    title: const Text('Auto-confirm orders'),
                    subtitle: const Text('Skip manual confirmation step'),
                    value: false,
                    onChanged: (_) {},
                  ),
                  SwitchListTile(
                    title: const Text('Low stock alerts'),
                    subtitle: const Text('Send notifications when stock is low'),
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
