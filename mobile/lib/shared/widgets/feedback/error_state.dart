import 'package:flutter/material.dart';

import '../../../design/design.dart';

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.title, this.message, this.onRetry});

  final String title;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Reveal(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.danger.withValues(alpha: 0.5),
                  ),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  size: 30,
                  color: AppColors.danger,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                style: AppType.display(32),
                textAlign: TextAlign.center,
              ),
              if (message != null) ...[
                const SizedBox(height: 10),
                Text(
                  message!,
                  style: AppType.body(13, color: AppColors.muted),
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (onRetry != null) ...[
                const SizedBox(height: 24),
                AppButton(
                  label: 'Retry',
                  onPressed: onRetry,
                  expand: false,
                  variant: AppButtonVariant.outline,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
