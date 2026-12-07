import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import 'navigator_state.dart';

class SnowAppNavigator extends ConsumerStatefulWidget {
  final String currentLocation;

  const SnowAppNavigator({super.key, required this.currentLocation});

  @override
  ConsumerState<SnowAppNavigator> createState() => _SnowAppNavigatorState();
}

class _SnowAppNavigatorState extends ConsumerState<SnowAppNavigator> {
  final _filterController = TextEditingController();

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(navFilterProvider);
    final favorites = ref.watch(navFavoritesProvider);
    final history = ref.watch(navHistoryProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_filterController.text != filter) {
      _filterController.text = filter;
      _filterController.selection = TextSelection.collapsed(
        offset: filter.length,
      );
    }

    return ClipRect(
      child: Container(
        width: 265,
        decoration: BoxDecoration(
          color: isDark ? AppTheme.snowSidebarBgDark : AppTheme.snowSidebarBg,
          border: Border(
            right: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: IconButton(
                      icon: const Icon(Icons.menu, size: 18),
                      tooltip: 'Toggle navigator (Ctrl+B)',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      onPressed: () {
                        final screenWidth = MediaQuery.sizeOf(context).width;
                        if (screenWidth < 900) {
                          Scaffold.of(context).openDrawer();
                        } else {
                          final notifier = ref.read(navCollapsedProvider.notifier);
                          notifier.state = !notifier.state;
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: SizedBox(
                      height: 32,
                      child: TextField(
                  controller: _filterController,
                  onChanged: (v) =>
                      ref.read(navFilterProvider.notifier).state = v,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Filter navigator',
                    hintStyle: const TextStyle(fontSize: 13),
                    prefixIcon: const Icon(Icons.search, size: 16),
                    suffixIcon: filter.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 14),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                            onPressed: () {
                              _filterController.clear();
                              ref.read(navFilterProvider.notifier).state = '';
                            },
                          )
                        : null,
                    contentPadding: EdgeInsets.zero,
                    filled: true,
                    fillColor: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: BorderSide(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: BorderSide(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: BorderSide(color: theme.colorScheme.primary),
                    ),
                  ),
                ),
              ),
            ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  if (favorites.isNotEmpty)
                    _NavSection(
                      id: 'favorites',
                      label: 'Favorites',
                      icon: Icons.star,
                      iconColor: Colors.amber,
                      children: [
                        for (final m in allModules)
                          if (favorites.contains(m.id) &&
                              _matchesFilter(m, filter))
                            _ModuleItem(
                              module: m,
                              isActive:
                                  _isActive(m, widget.currentLocation),
                              isFavorite: true,
                              onTap: () => _navigateTo(context, ref, m),
                              onToggleFavorite: () => ref
                                  .read(navFavoritesProvider.notifier)
                                  .toggle(m.id),
                            ),
                      ],
                    ),
                  if (history.isNotEmpty && filter.isEmpty)
                    _NavSection(
                      id: 'history',
                      label: 'History',
                      icon: Icons.history,
                      children: [
                        for (final entry in history)
                          _HistoryItem(
                            entry: entry,
                            onTap: () => context.go(entry.route),
                          ),
                      ],
                    ),
                  for (final group in appMenuGroups)
                    if (_groupMatchesFilter(group, filter))
                      _NavSection(
                        id: group.id,
                        label: group.label,
                        icon: group.icon,
                        children: [
                          for (final m in group.modules)
                            if (_matchesFilter(m, filter))
                              _ModuleItem(
                                module: m,
                                isActive:
                                    _isActive(m, widget.currentLocation),
                                isFavorite: favorites.contains(m.id),
                                onTap: () => _navigateTo(context, ref, m),
                                onToggleFavorite: () => ref
                                    .read(navFavoritesProvider.notifier)
                                    .toggle(m.id),
                              ),
                        ],
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _matchesFilter(NavModule m, String filter) {
    if (filter.isEmpty) return true;
    final q = filter.toLowerCase();
    return m.label.toLowerCase().contains(q) ||
        m.group.toLowerCase().contains(q);
  }

  bool _groupMatchesFilter(NavMenuGroup g, String filter) {
    if (filter.isEmpty) return true;
    final q = filter.toLowerCase();
    if (g.label.toLowerCase().contains(q)) return true;
    return g.modules.any((m) => _matchesFilter(m, filter));
  }

  bool _isActive(NavModule m, String location) {
    return location == m.route || location.startsWith('${m.route}/');
  }

  void _navigateTo(BuildContext context, WidgetRef ref, NavModule m) {
    ref.read(navHistoryProvider.notifier).recordVisit(
          m.label,
          m.route,
          m.icon,
        );
    context.go(m.route);
  }
}

class _NavSection extends ConsumerWidget {
  final String id;
  final String label;
  final IconData icon;
  final Color? iconColor;
  final List<Widget> children;

  const _NavSection({
    required this.id,
    required this.label,
    required this.icon,
    this.iconColor,
    required this.children,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expanded = ref.watch(navSectionExpandedProvider(id));
    final theme = Theme.of(context);

    if (children.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            ref.read(navSectionExpandedProvider(id).notifier).state =
                !expanded;
          },
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 16,
                  color:
                      iconColor ?? theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurfaceVariant,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: expanded ? 0 : -0.25,
                  duration: const Duration(milliseconds: 150),
                  child: Icon(
                    Icons.expand_more,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: Column(children: children),
          secondChild: const SizedBox(width: double.infinity, height: 0),
          crossFadeState: expanded
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          duration: const Duration(milliseconds: 150),
          sizeCurve: Curves.easeInOut,
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _ModuleItem extends StatefulWidget {
  final NavModule module;
  final bool isActive;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const _ModuleItem({
    required this.module,
    required this.isActive,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  State<_ModuleItem> createState() => _ModuleItemState();
}

class _ModuleItemState extends State<_ModuleItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          margin: const EdgeInsets.only(left: 16),
          decoration: BoxDecoration(
            color: widget.isActive
                ? (isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : theme.colorScheme.primaryContainer
                        .withValues(alpha: 0.5))
                : _hovered
                    ? (isDark
                        ? Colors.white.withValues(alpha: 0.04)
                        : Colors.black.withValues(alpha: 0.03))
                    : null,
            border: widget.isActive
                ? Border(
                    left: BorderSide(
                      color: theme.colorScheme.primary,
                      width: 3,
                    ),
                  )
                : null,
          ),
          child: Row(
            children: [
              if (_hovered || widget.isFavorite)
                GestureDetector(
                  onTap: widget.onToggleFavorite,
                  child: Tooltip(
                    message: widget.isFavorite
                        ? 'Remove from favorites'
                        : 'Add to favorites',
                    child: Icon(
                      widget.isFavorite ? Icons.star : Icons.star_border,
                      size: 14,
                      color: widget.isFavorite
                          ? Colors.amber
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                const SizedBox(width: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.module.label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: widget.isActive
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                    fontWeight: widget.isActive
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final HistoryEntry entry;
  final VoidCallback onTap;

  const _HistoryItem({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4)
            .copyWith(left: 28),
        child: Row(
          children: [
            Icon(entry.icon,
                size: 14, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                entry.label,
                style: theme.textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              _relativeTime(entry.visitedAt),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
