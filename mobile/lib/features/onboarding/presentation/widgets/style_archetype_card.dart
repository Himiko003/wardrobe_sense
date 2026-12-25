import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../wardrobe/data/models/wardrobe_enums.dart';

/// Interactive tactile lookbook card for a style archetype in onboarding.
///
/// Features:
/// - Selected cards receive a 1.5px Deep Olive border (#233329) and a Light Sage badge (#8FA395).
/// - Unselected cards sit calmly on secondary surface (#F2EFE9) with subtle 1px hairline (#DCE2DD).
/// - Editorial typography with DM Mono metadata.
class StyleArchetypeCard extends StatelessWidget {
  const StyleArchetypeCard({
    super.key,
    required this.style,
    required this.title,
    required this.vibe,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final WardrobeStyle style;
  final String title;
  final String vibe;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: AnimatedScale(
        scale: isSelected ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryCanvas : AppColors.secondarySurface,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isSelected
                  ? AppColors.deepLuxuryAccent // 1.5px Deep Olive border (#233329)
                  : AppColors.hairlineDivider, // 1px subtle botanical border (#DCE2DD)
              width: isSelected ? 1.5 : 1.0,
            ),
            boxShadow: const [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Minimalist Square Pill for Icon
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.deepLuxuryAccent
                          : AppColors.sageSurfaceTint,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: isSelected
                          ? AppColors.primaryCanvas
                          : AppColors.deepLuxuryAccent,
                    ),
                  ),
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sageSurfaceTint,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                        border: Border.all(
                          color: AppColors.deepLuxuryAccent.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        'SELECTED',
                        style: AppType.label(size: 9, color: AppColors.deepLuxuryAccent, weight: FontWeight.w700, tracking: 1.0),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: AppColors.hairlineDivider,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        '+ ADD',
                        style: AppType.label(size: 8.5, color: AppColors.secondaryMutedText, weight: FontWeight.w500, tracking: 0.8),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              // Vibe tag in DM Mono
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.sageSurfaceTint
                      : AppColors.primaryCanvas.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  vibe.toUpperCase(),
                  style: AppType.label(size: 9, color: AppColors.deepLuxuryAccent, weight: FontWeight.w700, tracking: 1.2),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: AppType.body(15, weight: FontWeight.w700, color: AppColors.primaryTypographyInk),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppType.body(12, color: AppColors.secondaryMutedText, height: 1.35),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
