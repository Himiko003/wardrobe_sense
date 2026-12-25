import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../motion/motion_widgets.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_motion.dart';
import '../tokens/app_typography.dart';

/// Round hairline-bordered icon button used for header actions and overlays.
/// Guarantees a minimum 44x44 interactive touch target (WCAG / R-03).
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    super.key,
    this.size = 44,
    this.badge,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final double size;
  final int? badge;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final hitSize = math.max(size + 4, 44.0);

    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onPressed,
        semanticLabel: tooltip,
        focusRadius: AppRadius.pill,
        child: SizedBox(
          width: hitSize,
          height: hitSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: AppColors.pureWhite,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active
                        ? AppColors.sageInk
                        : AppColors.controlBorder,
                  ),
                ),
                child: Icon(
                  icon,
                  size: math.max(size * 0.45, 18.0),
                  color: active
                      ? AppColors.sageInk
                      : AppColors.primaryTypographyInk,
                ),
              ),
              if (badge != null && badge! > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.deepLuxuryAccent,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '$badge',
                      style: AppType.label(
                        size: 10,
                        color: AppColors.primaryCanvas,
                        weight: FontWeight.w700,
                        tracking: 0,
                      ),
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
