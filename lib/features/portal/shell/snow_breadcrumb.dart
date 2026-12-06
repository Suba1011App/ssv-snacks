import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import 'navigator_state.dart';

class SnowBreadcrumb extends StatelessWidget {
  final String location;

  const SnowBreadcrumb({super.key, required this.location});

  @override
  Widget build(BuildContext context) {
    final crumbs = _buildCrumbs();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 36,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.snowSidebarBgDark : const Color(0xFFECEFF1),
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: Row(
        children: [
          for (int i = 0; i < crumbs.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            if (i < crumbs.length - 1)
              InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: crumbs[i].route != null
                    ? () => _navigate(context, crumbs[i].route!)
                    : null,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Text(
                    crumbs[i].label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              )
            else
              Text(
                crumbs[i].label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
          ],
        ],
      ),
    );
  }

  List<_Crumb> _buildCrumbs() {
    final crumbs = <_Crumb>[
      const _Crumb(label: 'Home', route: '/portal/dashboard'),
    ];

    final module = moduleForRoute(location);
    if (module != null) {
      crumbs.add(_Crumb(label: module.group));

      final segments = location.split('/');
      // If we're on a detail page (has an ID segment after the table)
      if (segments.length > 3) {
        crumbs.add(_Crumb(label: module.label, route: module.route));
        crumbs.add(_Crumb(label: segments.last));
      } else {
        crumbs.add(_Crumb(label: module.label));
      }
    }

    return crumbs;
  }

  void _navigate(BuildContext context, String route) {
    context.go(route);
  }
}

class _Crumb {
  final String label;
  final String? route;

  const _Crumb({required this.label, this.route});
}
