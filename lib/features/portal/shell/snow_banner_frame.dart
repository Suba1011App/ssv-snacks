import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_labels.dart';
import '../../../core/demo/demo_data.dart';
import '../../../core/demo/demo_providers.dart' show demoUnreadCountProvider, themeModeProvider;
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
          _BannerIconButton(
            icon: Icons.menu,
            tooltip: 'Toggle navigator (Ctrl+B)',
            onPressed: () {
              if (isNarrow) {
                Scaffold.of(context).openDrawer();
              } else {
                final notifier = ref.read(navCollapsedProvider.notifier);
                notifier.state = !notifier.state;
              }
            },
          ),
          const SizedBox(width: 8),
          const Icon(Icons.storefront, color: Colors.white, size: 22),
          const SizedBox(width: 8),
          if (!isNarrow)
            Text(
              AppLabels.businessName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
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
            icon: Icons.help_outline,
            tooltip: 'Help',
            onPressed: () {},
          ),
          _PortalNotificationBell(ref: ref),
          const SizedBox(width: 4),
          _UserAvatarMenu(ref: ref),
        ],
      ),
    );
  }
}

class _GlobalSearchField extends StatefulWidget {
  final bool compact;
  const _GlobalSearchField({this.compact = false});

  @override
  State<_GlobalSearchField> createState() => _GlobalSearchFieldState();
}

class _GlobalSearchFieldState extends State<_GlobalSearchField> {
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
      if (m.label.toLowerCase().contains(q)) {
        results.add(_SearchResult(
          label: m.label,
          subtitle: m.group,
          icon: m.icon,
          route: m.route,
        ));
      }
    }

    for (final order in DemoData.orders) {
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

    for (final r in DemoData.retailers) {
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

    for (final p in DemoData.products) {
      if (p.name.toLowerCase().contains(q)) {
        results.add(_SearchResult(
          label: p.name,
          subtitle: 'Product',
          icon: Icons.category_outlined,
          route: '/portal/products/${p.id}',
        ));
      }
    }

    setState(() => _results = results.take(8).toList());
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
            hintText: 'Search modules, orders, retailers...',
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
    return PopupMenuButton<String>(
      offset: const Offset(0, 48),
      tooltip: 'User menu',
      onSelected: (value) {
        if (value == 'theme') {
          final current = ref.read(themeModeProvider);
          ref.read(themeModeProvider.notifier).state =
              current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: 'profile',
          child: ListTile(
            leading: Icon(Icons.person_outline),
            title: Text('Profile'),
            dense: true,
          ),
        ),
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
      child: const CircleAvatar(
        radius: 15,
        backgroundColor: AppTheme.snowNavyLight,
        child: Text(
          'B',
          style: TextStyle(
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
