import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../motion/motion_widgets.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_motion.dart';
import '../tokens/app_typography.dart';

/// Editorial notification banner in Light Sage Luxury Editorial tokens.
class EditorialToast {
  EditorialToast._();

  static void show(
    BuildContext context, {
    required String message,
    String? title,
    IconData icon = Icons.checkroom_outlined,
    String? actionLabel,
    VoidCallback? onAction,
    bool isError = false,
    Duration duration = const Duration(milliseconds: 3500),
  }) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    final bg = isError ? AppColors.dangerTint : AppColors.deepLuxuryAccent;
    final borderColor = isError ? AppColors.danger : AppColors.deepLuxuryAccent;
    final titleColor = isError ? AppColors.danger : AppColors.sageSurfaceTint;
    final bodyColor = isError ? AppColors.primaryTypographyInk : AppColors.primaryCanvas;
    final iconBg = isError
        ? AppColors.danger.withValues(alpha: 0.12)
        : AppColors.primaryCanvas.withValues(alpha: 0.12);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: Colors.transparent,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: duration,
        content: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: borderColor, width: 1.0),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: iconBg,
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: isError ? AppColors.danger : AppColors.primaryCanvas,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null) ...[
                          Text(
                            title.toUpperCase(),
                            style: AppType.label(
                              size: 11,
                              color: titleColor,
                              weight: FontWeight.w700,
                              tracking: 0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                        ],
                        Text(
                          message,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.body(
                            13,
                            color: bodyColor,
                            weight: FontWeight.w500,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (actionLabel != null && onAction != null) ...[
                    const SizedBox(width: 12),
                    Pressable(
                      onTap: () {
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        onAction();
                      },
                      semanticLabel: actionLabel,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isError
                              ? AppColors.danger
                              : AppColors.primaryCanvas,
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: Text(
                          actionLabel.toUpperCase(),
                          style: AppType.label(
                            size: 11,
                            color: isError
                                ? AppColors.primaryCanvas
                                : AppColors.deepLuxuryAccent,
                            weight: FontWeight.w700,
                            tracking: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
