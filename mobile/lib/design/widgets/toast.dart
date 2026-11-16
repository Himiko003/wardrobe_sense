import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../motion/motion_widgets.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';
import 'primitives.dart';

/// Editorial floating notification banner ("Noir Atelier" design language).
///
/// Features frosted glass backdrop, glowing hairline border, illuminated icon,
/// crisp high-contrast typography, and an interactive neon accent CTA pill.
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: Colors.transparent,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: duration,
        content: GlassSurface(
          radius: 20,
          blur: 24,
          tint: const Color(0xF2121214),
          borderColor: isError
              ? AppColors.danger.withValues(alpha: 0.6)
              : AppColors.acid.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // Glowing Icon Badge
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isError
                      ? AppColors.danger.withValues(alpha: 0.15)
                      : AppColors.acid.withValues(alpha: 0.15),
                  border: Border.all(
                    color: isError
                        ? AppColors.danger.withValues(alpha: 0.4)
                        : AppColors.acid.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Icon(
                    icon,
                    size: 19,
                    color: isError ? AppColors.danger : AppColors.acid,
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Text Content
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null) ...[
                      Text(
                        title.toUpperCase(),
                        style: AppType.label(
                          size: 9.5,
                          color: isError ? AppColors.danger : AppColors.acid,
                          weight: FontWeight.w700,
                          tracking: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body(
                        13,
                        color: AppColors.bone,
                        weight: FontWeight.w500,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),

              // Action Button
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(width: 12),
                Pressable(
                  onTap: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    onAction();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.acid,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.acid.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          actionLabel.toUpperCase(),
                          style: AppType.label(
                            size: 10,
                            color: AppColors.voidBlack,
                            weight: FontWeight.w700,
                            tracking: 0.6,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 12,
                          color: AppColors.voidBlack,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

