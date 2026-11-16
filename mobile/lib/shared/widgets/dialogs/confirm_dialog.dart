import 'package:flutter/material.dart';

import '../../../design/design.dart';

class ConfirmDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    String? message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool isDestructive = false,
  }) async {
    final result = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: AppColors.charcoal.withValues(alpha: 0.45),
      transitionDuration: AppMotion.base,
      pageBuilder: (context, _, _) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Material(
              color: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.hairlineStrong),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.charcoal.withValues(alpha: 0.12),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MonoLabel(
                        isDestructive ? 'Confirm action' : 'Please confirm',
                        color: isDestructive
                            ? AppColors.danger
                            : AppColors.mutedOlive,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        title,
                        style: AppType.display(
                          26,
                          color: AppColors.softBlack,
                        ),
                      ),
                      if (message != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          message,
                          style: AppType.body(14, color: AppColors.charcoal),
                        ),
                      ],
                      const SizedBox(height: 28),
                      AppButton(
                        label: confirmLabel,
                        showArrow: false,
                        onPressed: () => Navigator.of(context).pop(true),
                        variant: isDestructive
                            ? AppButtonVariant.outline
                            : AppButtonVariant.filled,
                      ),
                      const SizedBox(height: 8),
                      AppButton(
                        label: cancelLabel,
                        showArrow: false,
                        variant: AppButtonVariant.ghost,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.expoOut,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );

    return result ?? false;
  }
}
