import 'package:flutter/material.dart';

import '../../../design/design.dart';

class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.title,
    this.message,
    this.retryLabel = 'Retry',
    this.onRetry,
  });

  final String title;
  final String? message;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: AppColors.dangerTint,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.danger),
                  ),
                  child: const Icon(
                    Icons.error_outline_rounded,
                    size: 30,
                    color: AppColors.danger,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  title,
                  style: AppType.display(
                    28,
                    color: AppColors.primaryTypographyInk,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (message != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    message!,
                    style: AppType.body(
                      13.5,
                      color: AppColors.secondaryMutedText,
                      height: 1.45,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (onRetry != null) ...[
                  const SizedBox(height: 22),
                  AppButton(
                    label: retryLabel,
                    onPressed: onRetry,
                    expand: false,
                    showArrow: false,
                    variant: AppButtonVariant.outline,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
