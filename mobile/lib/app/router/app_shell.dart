import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design/tokens/app_colors.dart';
import '../../design/tokens/app_motion.dart';
import '../../design/tokens/app_typography.dart';
import '../../design/widgets/floating_nav_bar.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../l10n/app_localizations.dart';

/// Root adaptive navigation shell:
/// - Desktop (`>= 900px`): Light Sage Editorial left navigation rail
///   (extended labels at `>= 1180px`, compact rail `900..1179px`).
/// - Mobile & Tablet (`< 900px`): Grounded [FloatingNavBar] reserving exact
///   bottom clearance (`extendBody: false`) so content and modals are never
///   occluded.
///
/// Navigation chrome slides/hides on sub-routes deeper than a tab root.
class AppShell extends ConsumerWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const double desktopBreakpoint = 900;
  static const double extendedRailBreakpoint = 1180;

  List<({int branchIndex, FloatingNavItem item})> _buildDestinations(
    BuildContext context, {
    required bool isAuthenticated,
  }) {
    final l10n = AppLocalizations.of(context);

    final all = <({int branchIndex, FloatingNavItem item})>[
      (
        branchIndex: 0,
        item: FloatingNavItem(
          label: l10n?.navHome ?? 'Home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
        ),
      ),
      (
        branchIndex: 1,
        item: FloatingNavItem(
          label: l10n?.navWardrobe ?? 'Wardrobe',
          icon: Icons.checkroom_outlined,
          selectedIcon: Icons.checkroom_rounded,
        ),
      ),
      (
        branchIndex: 2,
        item: FloatingNavItem(
          label: l10n?.navShop ?? 'Shop',
          icon: Icons.shopping_bag_outlined,
          selectedIcon: Icons.shopping_bag_rounded,
        ),
      ),
      (
        branchIndex: 3,
        item: FloatingNavItem(
          label: l10n?.navStylist ?? 'Stylist',
          icon: Icons.style_outlined,
          selectedIcon: Icons.style_rounded,
        ),
      ),
      (
        branchIndex: 4,
        item: FloatingNavItem(
          label: l10n?.navProfile ?? 'Profile',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
        ),
      ),
    ];

    if (isAuthenticated) {
      return all;
    }
    return all
        .where((d) => d.branchIndex == 2 || d.branchIndex == 4)
        .toList(growable: false);
  }

  void _onDestinationSelected(
    int visibleIndex,
    List<({int branchIndex, FloatingNavItem item})> destinations,
  ) {
    final branchIndex = destinations[visibleIndex].branchIndex;
    navigationShell.goBranch(
      branchIndex,
      initialLocation: branchIndex == navigationShell.currentIndex,
    );
  }

  bool _isTabRoot(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    final segments = path.split('/').where((s) => s.isNotEmpty).length;
    return segments <= 1;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showNav = _isTabRoot(context);
    final isAuthenticated =
        ref.watch(authControllerProvider) is AuthStateAuthenticated;
    final destinations = _buildDestinations(
      context,
      isAuthenticated: isAuthenticated,
    );
    final items = destinations.map((d) => d.item).toList(growable: false);
    final matchedIndex = destinations.indexWhere(
      (d) => d.branchIndex == navigationShell.currentIndex,
    );
    final currentVisibleIndex = matchedIndex >= 0 ? matchedIndex : 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final isDesktop = width >= desktopBreakpoint;
        final isExtended = width >= extendedRailBreakpoint;

        if (isDesktop) {
          return Scaffold(
            backgroundColor: AppColors.primaryCanvas,
            body: Row(
              children: [
                if (showNav) ...[
                  _EditorialDesktopRail(
                    items: items,
                    currentIndex: currentVisibleIndex,
                    extended: isExtended,
                    onSelected: (index) =>
                        _onDestinationSelected(index, destinations),
                  ),
                  const VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: AppColors.hairlineDivider,
                  ),
                ],
                Expanded(
                  child: Semantics(
                    container: true,
                    explicitChildNodes: true,
                    child: navigationShell,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.primaryCanvas,
          extendBody: false,
          body: navigationShell,
          bottomNavigationBar: showNav
              ? FloatingNavBar(
                  items: items,
                  currentIndex: currentVisibleIndex,
                  onSelected: (index) =>
                      _onDestinationSelected(index, destinations),
                )
              : null,
        );
      },
    );
  }
}

class _EditorialDesktopRail extends StatelessWidget {
  const _EditorialDesktopRail({
    required this.items,
    required this.currentIndex,
    required this.extended,
    required this.onSelected,
  });

  final List<FloatingNavItem> items;
  final int currentIndex;
  final bool extended;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Material(
        key: const ValueKey('editorial_desktop_rail'),
        color: AppColors.secondarySurface,
        child: SizedBox(
          width: extended ? 212 : 84,
          child: SafeArea(
            right: false,
            child: Column(
              crossAxisAlignment: extended
                  ? CrossAxisAlignment.stretch
                  : CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    extended ? 20 : 12,
                    24,
                    extended ? 20 : 12,
                    20,
                  ),
                  child: extended
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'WARDROBE SENSE',
                              style: AppType.label(
                                size: 11.5,
                                weight: FontWeight.w700,
                                tracking: 1.4,
                                color: AppColors.deepLuxuryAccent,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: 28,
                              height: 1.5,
                              color: AppColors.sageInk,
                            ),
                          ],
                        )
                      : Text(
                          'WS',
                          style: AppType.heading(
                            22,
                            weight: FontWeight.w700,
                            color: AppColors.deepLuxuryAccent,
                          ),
                        ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(
                      horizontal: extended ? 12 : 8,
                      vertical: 4,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 4),
                    itemBuilder: (context, index) => _DesktopRailDestination(
                      item: items[index],
                      selected: index == currentIndex,
                      extended: extended,
                      onPressed: () => onSelected(index),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopRailDestination extends StatefulWidget {
  const _DesktopRailDestination({
    required this.item,
    required this.selected,
    required this.extended,
    required this.onPressed,
  });

  final FloatingNavItem item;
  final bool selected;
  final bool extended;
  final VoidCallback onPressed;

  @override
  State<_DesktopRailDestination> createState() =>
      _DesktopRailDestinationState();
}

class _DesktopRailDestinationState extends State<_DesktopRailDestination> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.item.enabled;
    final bgColor = !enabled
        ? Colors.transparent
        : widget.selected
            ? AppColors.sageSurfaceTint
            : _hovered
                ? AppColors.primaryCanvas.withValues(alpha: 0.65)
                : Colors.transparent;
    final fgColor = !enabled
        ? AppColors.secondaryMutedText.withValues(alpha: 0.38)
        : widget.selected
            ? AppColors.deepLuxuryAccent
            : AppColors.secondaryMutedText;

    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.item.label,
      onTap: enabled ? widget.onPressed : null,
      child: ExcludeSemantics(
        child: FocusableActionDetector(
          enabled: enabled,
          mouseCursor:
              enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          onShowFocusHighlight: (focused) {
            if (_focused != focused) {
              setState(() => _focused = focused);
            }
          },
          onShowHoverHighlight: (hovered) {
            if (_hovered != hovered) {
              setState(() => _hovered = hovered);
            }
          },
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                if (enabled) widget.onPressed();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? widget.onPressed : null,
            child: AnimatedContainer(
              duration: AppMotion.nav,
              curve: AppMotion.expoOut,
              constraints: const BoxConstraints(minHeight: 48),
              padding: EdgeInsets.symmetric(
                horizontal: widget.extended ? 14 : 6,
                vertical: widget.extended ? 12 : 8,
              ),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(AppRadius.xs),
                border: Border.all(
                  color: _focused
                      ? AppColors.deepLuxuryAccent
                      : widget.selected
                          ? AppColors.controlBorder.withValues(alpha: 0.45)
                          : Colors.transparent,
                  width: _focused ? 2 : 1,
                ),
              ),
              child: widget.extended
                  ? Row(
                      children: [
                        Icon(
                          widget.selected
                              ? widget.item.selectedIcon
                              : widget.item.icon,
                          size: 21,
                          color: fgColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.body(
                              13,
                              weight: widget.selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: fgColor,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.selected
                              ? widget.item.selectedIcon
                              : widget.item.icon,
                          size: 21,
                          color: fgColor,
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.item.label,
                            maxLines: 1,
                            style: AppType.body(
                              11,
                              weight: widget.selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: fgColor,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
