import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../config/app_config.dart';
import '../providers/toast_provider.dart';
import '../widgets/offline_banner.dart';
import '../design/design_profile.dart';
import '../l10n/appmuse_product_strings.dart';


/// A single tab entry for the bottom navigation bar.
class TabItem {
  final IconData icon;
  final String label;
  final String path;

  const TabItem({
    required this.icon,
    required this.label,
    required this.path,
  });
}

/// Main scaffold with bottom navigation for the primary app tabs.
class MainShell extends StatelessWidget {
  const MainShell({
    required this.child,
    super.key,
  });

  final Widget child;

  // AI: Configure your app tabs below (minimum 2 required for archetypes
  // with bottom-nav). Utility + game archetypes set AppConfig.bottomNavEnabled
  // to false and MainShell renders the child directly — tabs are ignored.
  // Conditionals on AppConfig flags keep CRUD behavior identical to today
  // (both defaults true) while letting non-CRUD archetypes opt out of tabs.
  // APPBUILDER-GENERATED-NAVIGATION
  static List<TabItem> get tabs => <TabItem>[
        const TabItem(icon: Icons.home, label: 'خانه', path: '/'),
        TabItem(icon: Icons.photo_outlined, label: AppmuseProductStrings.text('feature.community.nav'), path: '/community'),
        const TabItem(icon: Icons.person, label: 'پروفایل', path: '/profile'),
      ];

  @override
  Widget build(BuildContext context) {
    // ToastHost overlays the toast provider's current message above the
    // Scaffold body so toasts render correctly over FABs, bottom nav, and
    // modal screens. Feature screens fire toasts via
    // `ref.read(toastProvider.notifier).{info,success,warning,error}(...)`.
    return ToastHost(
      child: Scaffold(
        body: Column(
          children: [
            const OfflineBanner(),
            Expanded(child: child),
          ],
        ),
        bottomNavigationBar: AppConfig.bottomNavEnabled
            ? NavigationBar(
                elevation: DesignProfileTokens.elevation,
                labelBehavior: DesignProfileTokens.alwaysShowNavigationLabels
                    ? NavigationDestinationLabelBehavior.alwaysShow
                    : NavigationDestinationLabelBehavior.onlyShowSelected,
                selectedIndex: _currentIndex(context),
                onDestinationSelected: (index) => _onTabTapped(context, index),
                destinations: [
                  for (final tab in tabs)
                    NavigationDestination(
                      icon: Icon(tab.icon),
                      label: tab.label,
                    ),
                ],
              )
            : null,
      ),
    );
  }

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    for (var i = tabs.length - 1; i >= 0; i--) {
      if (location == tabs[i].path || (tabs[i].path != '/' && location.startsWith('${tabs[i].path}/'))) {
        return i;
      }
    }
    return 0;
  }

  void _onTabTapped(BuildContext context, int index) {
    context.go(tabs[index].path);
  }
}
