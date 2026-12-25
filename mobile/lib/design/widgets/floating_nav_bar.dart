import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_motion.dart';
import '../tokens/app_typography.dart';

class FloatingNavItem {
  const FloatingNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.enabled = true,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool enabled;
}

/// "LIGHT SAGE GREEN LUXURY EDITORIAL" Mobile & Tablet Navigation Dock.
///
/// Refined Warm Ivory & Soft Mist Sage dock:
/// - Grounded cleanly inside the shell bottom slot (never occluding page content or modals).
/// - Centered compact dock on wider tablet viewports (`maxWidth: 480`).
/// - Crisp 220ms segmented indicator, readable 11px labels, and >=48px touch targets.
/// - Full keyboard traversal, Enter/Space activation, focus outline, and pointer cursor.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    required this.items,
    required this.currentIndex,
    required this.onSelected,
    super.key,
  });

  final List<FloatingNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottom = media.padding.bottom;
    final width = media.size.width;
    final horizontalMargin = width < 360 ? 8.0 : 16.0;

    return ColoredBox(
      color: AppColors.primaryCanvas,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.hairlineDivider, width: 1.0),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          horizontalMargin,
          8,
          horizontalMargin,
          10 + bottom,
        ),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Container(
              height: 60,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(
                  color: AppColors.hairlineDivider,
                  width: 1.0,
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final segment = constraints.maxWidth / items.length;
                  return Stack(
                    children: [
                      AnimatedPositioned(
                        duration: AppMotion.nav,
                        curve: AppMotion.expoOut,
                        left: segment * currentIndex,
                        top: 0,
                        width: segment,
                        height: constraints.maxHeight,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: AppColors.sageSurfaceTint,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: AppColors.controlBorder.withValues(alpha: 0.45),
                              width: 1.0,
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < items.length; i++)
                            Expanded(
                              child: _NavButton(
                                item: items[i],
                                selected: i == currentIndex,
                                onTap: () {
                                  if (!items[i].enabled) return;
                                  HapticFeedback.selectionClick();
                                  onSelected(i);
                                },
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatefulWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final FloatingNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.item.enabled;
    final fgColor = !enabled
        ? AppColors.secondaryMutedText.withValues(alpha: 0.38)
        : widget.selected
            ? AppColors.deepLuxuryAccent
            : AppColors.secondaryMutedText;

    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.item.label,
      onTap: enabled ? widget.onTap : null,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor:
            enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: (focused) {
          if (_focused != focused) {
            setState(() => _focused = focused);
          }
        },
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              if (enabled) widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? widget.onTap : null,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: _focused
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: AppColors.deepLuxuryAccent,
                      width: 2,
                    ),
                  )
                : null,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.selected ? widget.item.selectedIcon : widget.item.icon,
                    size: 20,
                    color: fgColor,
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.item.label,
                      maxLines: 1,
                      softWrap: false,
                      style: AppType.body(
                        11,
                        letterSpacing: 0.1,
                        color: fgColor,
                        weight: widget.selected
                            ? FontWeight.w700
                            : FontWeight.w500,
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
