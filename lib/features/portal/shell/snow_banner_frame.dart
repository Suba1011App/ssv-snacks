import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_labels.dart';
import '../../../core/demo/demo_providers.dart' show demoCurrentUserProvider, demoOrdersProvider, demoProductsProvider, demoRequestsProvider, demoRetailersProvider, demoRitmsProvider, demoRoleProvider, demoSctasksProvider, demoUnreadCountProvider, firebaseUserOverrideProvider, signOutCallbackProvider, themeModeProvider;
import '../../../shared/models/user_model.dart' show UserRole;
import '../routing/portal_route_constants.dart' show PortalRoutes;
import 'navigator_state.dart';

class SnowBannerFrame extends ConsumerWidget {
  const SnowBannerFrame({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isNarrow = screenWidth < 900;

    return Container(
      height: 48,
      color: AppTheme.snowNavy,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFFFF6B35), Color(0xFFFFB347)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            alignment: Alignment.center,
            child: const Text(
              'SSV',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const Spacer(),
          if (!isNarrow) const _GlobalSearchField(),
          if (isNarrow)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _GlobalSearchField(compact: true),
              ),
            ),
          if (!isNarrow) const SizedBox(width: 16),
          _BannerIconButton(
            icon: Icons.refresh,
            tooltip: 'Refresh',
            onPressed: () {
              final router = GoRouter.of(context);
              router.go(router.routeInformationProvider.value.uri.toString());
            },
          ),
          _BannerIconButton(
            icon: Icons.help_outline,
            tooltip: 'Help',
            onPressed: () => _showHelpDialog(context),
          ),
          _PortalNotificationBell(ref: ref),
          const SizedBox(width: 4),
          _UserAvatarMenu(ref: ref),
        ],
      ),
    );
  }
}

void _showHelpDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      return AlertDialog(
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
            Text(
              'If you are unable to place an order or need any assistance, please contact us:',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            _HelpContactTile(
              name: 'Vellingiri',
              phone: '9442008648',
              theme: theme,
            ),
            const SizedBox(height: 12),
            _HelpContactTile(
              name: 'Devi',
              phone: '6382199553',
              theme: theme,
            ),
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
                    child: Text(
                      'Available Mon–Sat, 7 AM – 9 PM',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it'),
          ),
        ],
      );
    },
  );
}

class _HelpContactTile extends StatelessWidget {
  final String name;
  final String phone;
  final ThemeData theme;
  const _HelpContactTile({required this.name, required this.phone, required this.theme});

  @override
  Widget build(BuildContext context) {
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
            child: Text(
              name[0],
              style: const TextStyle(color: Color(0xFFFF6B35), fontWeight: FontWeight.bold, fontSize: 16),
            ),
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

class _GlobalSearchField extends ConsumerStatefulWidget {
  final bool compact;
  const _GlobalSearchField({this.compact = false});

  @override
  ConsumerState<_GlobalSearchField> createState() => _GlobalSearchFieldState();
}

class _GlobalSearchFieldState extends ConsumerState<_GlobalSearchField> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  List<_SearchResult> _results = [];

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _removeOverlay();
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      _removeOverlay();
    }
  }

  void _search(String query) {
    if (query.isEmpty) {
      _removeOverlay();
      setState(() => _results = []);
      return;
    }

    final q = query.toLowerCase();
    final results = <_SearchResult>[];

    for (final m in allModules) {
      if (m.label.toLowerCase().contains(q) ||
          m.group.toLowerCase().contains(q)) {
        results.add(_SearchResult(
          label: m.label,
          subtitle: m.group,
          icon: m.icon,
          route: m.route,
        ));
      }
    }

    final orders = ref.read(demoOrdersProvider);
    for (final order in orders) {
      if (order.orderNo.toLowerCase().contains(q) ||
          (order.retailerSnapshot['shopName'] as String? ?? '')
              .toLowerCase()
              .contains(q)) {
        results.add(_SearchResult(
          label: order.orderNo,
          subtitle:
              order.retailerSnapshot['shopName'] as String? ?? 'Order',
          icon: Icons.receipt_long_outlined,
          route: '/portal/orders/${order.id}',
        ));
      }
    }

    final ritms = ref.read(demoRitmsProvider);
    for (final ritm in ritms) {
      if (ritm.number.toLowerCase().contains(q) ||
          ritm.catalogItemName.toLowerCase().contains(q)) {
        results.add(_SearchResult(
          label: ritm.number,
          subtitle: ritm.catalogItemName,
          icon: Icons.assignment_outlined,
          route: '/portal/ritms/${ritm.id}',
        ));
      }
    }

    final sctasks = ref.read(demoSctasksProvider);
    for (final task in sctasks) {
      if (task.number.toLowerCase().contains(q) ||
          task.shortDescription.toLowerCase().contains(q)) {
        results.add(_SearchResult(
          label: task.number,
          subtitle: task.shortDescription,
          icon: Icons.task_outlined,
          route: '/portal/sctasks/${task.id}',
        ));
      }
    }

    final requests = ref.read(demoRequestsProvider);
    for (final req in requests) {
      if (req.number.toLowerCase().contains(q) ||
          req.description.toLowerCase().contains(q)) {
        results.add(_SearchResult(
          label: req.number,
          subtitle: req.description,
          icon: Icons.receipt_long_outlined,
          route: '/portal/requests/${req.id}',
        ));
      }
    }

    final retailers = ref.read(demoRetailersProvider);
    for (final r in retailers) {
      if (r.shopName.toLowerCase().contains(q) ||
          r.ownerName.toLowerCase().contains(q)) {
        results.add(_SearchResult(
          label: r.shopName,
          subtitle: r.ownerName,
          icon: Icons.store_outlined,
          route: '/portal/retailers/${r.id}',
        ));
      }
    }

    final products = ref.read(demoProductsProvider);
    for (final p in products) {
      if (p.name.toLowerCase().contains(q)) {
        results.add(_SearchResult(
          label: p.name,
          subtitle: 'Product',
          icon: Icons.category_outlined,
          route: '/portal/products/${p.id}',
        ));
      }
    }

    setState(() => _results = results.take(10).toList());
    if (_results.isNotEmpty) {
      _showOverlay();
    } else {
      _removeOverlay();
    }
  }

  void _showOverlay() {
    _removeOverlay();
    final overlayWidth = widget.compact ? 280.0 : 340.0;
    _overlayEntry = OverlayEntry(
      builder: (_) => Positioned(
        width: overlayWidth,
        child: CompositedTransformFollower(
          link: _layerLink,
          offset: const Offset(0, 38),
          showWhenUnlinked: false,
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 4),
                shrinkWrap: true,
                itemCount: _results.length,
                itemBuilder: (_, i) {
                  final r = _results[i];
                  return ListTile(
                    dense: true,
                    leading: Icon(r.icon, size: 20),
                    title: Text(r.label,
                        style: const TextStyle(fontSize: 13)),
                    subtitle: Text(r.subtitle,
                        style: const TextStyle(fontSize: 11)),
                    onTap: () {
                      final route = r.route;
                      _controller.clear();
                      _focusNode.unfocus();
                      _removeOverlay();
                      setState(() => _results = []);
                      GoRouter.of(context).go(route);
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: SizedBox(
        width: widget.compact ? double.infinity : 340,
        height: 32,
        child: TextField(
          controller: _controller,
          focusNode: _focusNode,
          onChanged: _search,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Search orders, RITMs, tasks, requests...',
            hintStyle: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 13,
            ),
            prefixIcon: Icon(
              Icons.search,
              size: 18,
              color: Colors.white.withValues(alpha: 0.5),
            ),
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear,
                        size: 14,
                        color: Colors.white.withValues(alpha: 0.6)),
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 28, minHeight: 28),
                    onPressed: () {
                      _controller.clear();
                      _removeOverlay();
                      setState(() => _results = []);
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.1),
            contentPadding: const EdgeInsets.symmetric(vertical: 0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: Colors.white54),
            ),
          ),
        ),
      ),
    );
  }
}

class _UserAvatarMenu extends StatelessWidget {
  final WidgetRef ref;
  const _UserAvatarMenu({required this.ref});

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(demoCurrentUserProvider);
    final firstLetter = currentUser.name.isNotEmpty
        ? currentUser.name[0].toUpperCase()
        : '?';

    return PopupMenuButton<String>(
      offset: const Offset(0, 48),
      tooltip: 'User menu',
      onSelected: (value) {
        if (value == 'theme') {
          final current = ref.read(themeModeProvider);
          ref.read(themeModeProvider.notifier).state =
              current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
        } else if (value == 'role_retailer') {
          ref.read(firebaseUserOverrideProvider.notifier).state = null;
          ref.read(demoRoleProvider.notifier).state = UserRole.retailer;
        } else if (value == 'role_rep') {
          ref.read(firebaseUserOverrideProvider.notifier).state = null;
          ref.read(demoRoleProvider.notifier).state = UserRole.rep;
        } else if (value == 'role_owner') {
          ref.read(demoRoleProvider.notifier).state = UserRole.owner;
        } else if (value == 'logout') {
          final signOut = ref.read(signOutCallbackProvider);
          if (signOut != null) signOut();
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(currentUser.name),
            subtitle: Text(currentUser.role.name),
            dense: true,
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          enabled: false,
          child: ListTile(
            leading: Icon(Icons.swap_horiz),
            title: Text('Switch Role'),
            dense: true,
          ),
        ),
        const PopupMenuItem(
          value: 'role_owner',
          child: ListTile(
            leading: Icon(Icons.admin_panel_settings, size: 20),
            title: Text('Owner'),
            dense: true,
          ),
        ),
        const PopupMenuItem(
          value: 'role_retailer',
          child: ListTile(
            leading: Icon(Icons.store, size: 20),
            title: Text('Retailer'),
            dense: true,
          ),
        ),
        const PopupMenuItem(
          value: 'role_rep',
          child: ListTile(
            leading: Icon(Icons.person, size: 20),
            title: Text('Sales Rep'),
            dense: true,
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'theme',
          child: ListTile(
            leading: Icon(Icons.dark_mode_outlined),
            title: Text('Toggle Dark Mode'),
            dense: true,
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout',
          child: ListTile(
            leading: Icon(Icons.logout),
            title: Text('Sign Out'),
            dense: true,
          ),
        ),
      ],
      child: CircleAvatar(
        radius: 15,
        backgroundColor: const Color(0xFFFF6B35),
        child: Text(
          firstLetter,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SearchResult {
  final String label;
  final String subtitle;
  final IconData icon;
  final String route;

  const _SearchResult({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.route,
  });
}

class _PortalNotificationBell extends StatelessWidget {
  final WidgetRef ref;
  const _PortalNotificationBell({required this.ref});

  @override
  Widget build(BuildContext context) {
    final unread = ref.watch(demoUnreadCountProvider('uid_owner'));
    return _BannerIconButton(
      icon: Icons.notifications_outlined,
      tooltip: 'Notifications',
      onPressed: () => GoRouter.of(context).go(PortalRoutes.notifications),
      badge: unread,
    );
  }
}

class _BannerIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final int? badge;

  const _BannerIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    Widget child = IconButton(
      icon: Icon(icon, size: 20),
      color: AppTheme.snowTextOnNavy,
      tooltip: tooltip,
      onPressed: onPressed,
      splashRadius: 18,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
    );
    if (badge != null && badge! > 0) {
      child = Badge(
        label: Text('$badge', style: const TextStyle(fontSize: 10)),
        child: child,
      );
    }
    return child;
  }
}
