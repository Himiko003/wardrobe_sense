import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design/tokens/app_colors.dart';
import '../../design/tokens/app_motion.dart';
import '../../design/widgets/floating_nav_bar.dart';
import '../../l10n/app_localizations.dart';

/// Root shell: branch navigator + floating glass dock.
///
/// The dock slides away on detail / flow routes (anything deeper than a tab
/// root) so immersive pages like product detail get the whole screen.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  List<FloatingNavItem> _buildItems(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return [
      FloatingNavItem(
        label: l10n?.navHome ?? 'Home',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      FloatingNavItem(
        label: l10n?.navWardrobe ?? 'Wardrobe',
        icon: Icons.checkroom_outlined,
        selectedIcon: Icons.checkroom_rounded,
      ),
      FloatingNavItem(
        label: l10n?.navShop ?? 'Shop',
        icon: Icons.shopping_bag_outlined,
        selectedIcon: Icons.shopping_bag_rounded,
      ),
      FloatingNavItem(
        label: l10n?.navStylist ?? 'Stylist',
        icon: Icons.auto_awesome_outlined,
        selectedIcon: Icons.auto_awesome_rounded,
      ),
      FloatingNavItem(
        label: l10n?.navProfile ?? 'Profile',
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
      ),
    ];
  }

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  bool _isTabRoot(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    final segments = path.split('/').where((s) => s.isNotEmpty).length;
    return segments <= 1;
  }

  @override
  Widget build(BuildContext context) {
    final showDock = _isTabRoot(context);
    final items = _buildItems(context);

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: TweenAnimationBuilder<double>(
        tween: Tween(begin: showDock ? 1 : 0, end: showDock ? 1 : 0),
        duration: AppMotion.slow,
        curve: AppMotion.expoOut,
        builder: (context, v, child) {
          return ClipRect(
            child: Align(
              alignment: Alignment.bottomCenter,
              heightFactor: v,
              child: Opacity(
                opacity: v,
                child: Transform.translate(
                  offset: Offset(0, (1 - v) * 80),
                  child: child,
                ),
              ),
            ),
          );
        },
        child: FloatingNavBar(
          items: items,
          currentIndex: navigationShell.currentIndex,
          onSelected: _onDestinationSelected,
        ),
      ),
    );
  }
}
