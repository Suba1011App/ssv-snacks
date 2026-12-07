import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/models/user_model.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/constants/app_labels.dart';
import 'navigator_state.dart';
import 'snow_banner_frame.dart';
import 'snow_app_navigator.dart';
import 'snow_breadcrumb.dart';

const _kBreakpointWide = 900.0;

class SnowPortalShell extends ConsumerWidget {
  final Widget child;

  const SnowPortalShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCollapsed = ref.watch(navCollapsedProvider);
    final location = GoRouterState.of(context).matchedLocation;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyB, control: true): () {
          ref.read(navCollapsedProvider.notifier).state = !isCollapsed;
        },
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < _kBreakpointWide;
            final showInlineSidebar = !isNarrow && !isCollapsed;
            final showCollapsedStrip = !isNarrow && isCollapsed;

            return Scaffold(
              body: Column(
                children: [
                  const SnowBannerFrame(),
                  Expanded(
                    child: Row(
                      children: [
                        if (showCollapsedStrip)
                          Container(
                            width: 40,
                            decoration: BoxDecoration(
                              border: Border(
                                right: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                              ),
                            ),
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: IconButton(
                                  icon: const Icon(Icons.menu, size: 20),
                                  tooltip: 'Show navigator',
                                  onPressed: () {
                                    ref.read(navCollapsedProvider.notifier).state = false;
                                  },
                                ),
                              ),
                            ),
                          ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                          width: showInlineSidebar ? 265 : 0,
                          child: showInlineSidebar
                              ? SnowAppNavigator(
                                  currentLocation: location)
                              : const SizedBox.shrink(),
                        ),
                        Expanded(
                          child: SelectionArea(
                            child: Column(
                              children: [
                                SnowBreadcrumb(location: location),
                                Expanded(child: child),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              drawer: isNarrow
                  ? Drawer(
                      width: 280,
                      child: SafeArea(
                        child: SnowAppNavigator(
                          currentLocation: location,
                        ),
                      ),
                    )
                  : null,
              floatingActionButton: _DemoRoleSwitcherFab(ref: ref),
            );
          },
        ),
      ),
    );
  }
}

class _DemoRoleSwitcherFab extends StatelessWidget {
  final WidgetRef ref;
  const _DemoRoleSwitcherFab({required this.ref});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: 'role_switcher',
      onPressed: () => _showRolePicker(context),
      icon: const Icon(Icons.admin_panel_settings),
      label: const Text(AppLabels.roleOwner),
    );
  }

  void _showRolePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                AppLabels.switchRole,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag),
              title: const Text(AppLabels.roleRetailer),
              subtitle: const Text('Browse & order'),
              onTap: () {
                Navigator.pop(context);
                ref.read(demoRoleProvider.notifier).state = UserRole.retailer;
              },
            ),
            ListTile(
              leading: const Icon(Icons.support_agent),
              title: const Text(AppLabels.roleRep),
              subtitle: const Text('Manage retailers & book orders'),
              onTap: () {
                Navigator.pop(context);
                ref.read(demoRoleProvider.notifier).state = UserRole.rep;
              },
            ),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings),
              title: const Text(AppLabels.roleOwner),
              subtitle: const Text('ServiceNow Admin Portal'),
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
