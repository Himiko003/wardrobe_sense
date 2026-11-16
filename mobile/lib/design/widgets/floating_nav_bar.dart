import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_motion.dart';

class FloatingNavItem {
  const FloatingNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.isAccent = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool isAccent;
}

/// "LIGHT SAGE GREEN LUXURY EDITORIAL" Floating Navigation Dock.
///
/// Refined Warm Ivory & frosted Sage dock:
/// - Floating container hovering cleanly above bottom safe area.
/// - BackdropFilter blur (16px) with Warm Ivory (#FBF9F5 at 90% opacity).
/// - 1px subtle botanical hairline border (#DCE2DD).
/// - Active destination highlighted with a subtle Sage Green pill (#E6ECE8) and Deep Olive (#233329) icon/text.
/// - Inactive items in Muted Sage-Gray (#686E66).
/// - Refined boutique typography in DM Mono.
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
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 20 + bottom),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primaryCanvas.withValues(alpha: 0.90), // #FBF9F5 @ 90%
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: AppColors.hairlineDivider, // 1px border #DCE2DD
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.deepLuxuryAccent.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final segment = constraints.maxWidth / items.length;
                return Stack(
                  children: [
                    // Gliding subtle Sage Green pill (#E6ECE8) active indicator
                    AnimatedPositioned(
                      duration: AppMotion.slow,
                      curve: AppMotion.expoOut,
                      left: segment * currentIndex,
                      top: 0,
                      width: segment,
                      height: constraints.maxHeight,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.sageSurfaceTint, // #E6ECE8 (Soft Mist Sage pill)
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.primaryBrandAccent.withValues(alpha: 0.25),
                            width: 0.8,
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
                              isStylist: i == 3,
                              onTap: () {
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
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
    this.isStylist = false,
  });

  final FloatingNavItem item;
  final bool selected;
  final VoidCallback onTap;
  final bool isStylist;

  @override
  Widget build(BuildContext context) {
    // Active: Deep Olive (#233329), Inactive: Muted Sage-Gray (#686E66)
    final fgColor = selected
        ? AppColors.deepLuxuryAccent
        : AppColors.secondaryMutedText;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedScale(
                    scale: selected ? 1.05 : 1.0,
                    duration: AppMotion.slow,
                    curve: AppMotion.backOut,
                    child: Icon(
                      selected ? item.selectedIcon : item.icon,
                      size: 20,
                      color: fgColor,
                    ),
                  ),
                  if (isStylist && !selected)
                    Positioned(
                      top: -1,
                      right: -3,
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryBrandAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.label,
                    style: GoogleFonts.dmMono(
                      fontSize: 9.5,
                      letterSpacing: 0.8,
                      color: fgColor,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 3),
                    Container(
                      width: 3,
                      height: 3,
                      decoration: const BoxDecoration(
                        color: AppColors.deepLuxuryAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
