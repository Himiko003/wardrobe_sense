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
                ? AppColors.primaryCanvas
                : AppColors.secondarySurface,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            border: Border.all(
              color: isSelected
                  ? AppColors.deepLuxuryAccent
                  : AppColors.hairlineDivider,
              width: isSelected ? 1.5 : 1.0,
            ),
            boxShadow: const [],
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
                        ? AppColors.hairlineDivider
                        : Colors.transparent,
                    width: 1.0,
                  ),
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
                        color: AppColors.primaryTypographyInk,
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
              if (isSelected)
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: AppColors.deepLuxuryAccent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: AppColors.primaryCanvas,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

