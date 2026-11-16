import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// A sensory luxury color swatch tile with tactile depth and 3D border lighting.
class ColorSwatchCard extends StatelessWidget {
  const ColorSwatchCard({
    super.key,
    required this.name,
    required this.color,
    required this.shadeDescription,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final Color color;
  final String shadeDescription;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: AnimatedScale(
        scale: isSelected ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.white.withValues(alpha: 0.95)
                : Colors.white.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryInkLight
                  : AppColors.subtleBorder.withValues(alpha: 0.4),
              width: isSelected ? 1.5 : 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? Colors.black.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.03),
                blurRadius: isSelected ? 16 : 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // Minimalist Square Color Swatch Pill
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: color.computeLuminance() > 0.75
                        ? AppColors.subtleBorder
                        : Colors.transparent,
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Color Identity
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body(
                        13,
                        weight: FontWeight.w700,
                        color: AppColors.primaryInkLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      shadeDescription,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body(
                        11,
                        color: AppColors.secondaryMutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // [SELECTED] Badge in JetBrains Mono
              if (isSelected)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.aiSlate,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    '[SELECTED]',
                    style: AppType.label(
                      size: 8.5,
                      weight: FontWeight.w700,
                      tracking: 0.6,
                      color: AppColors.acidVolt,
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

