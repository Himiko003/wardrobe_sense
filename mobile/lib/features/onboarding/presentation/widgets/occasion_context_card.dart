import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../wardrobe/data/models/wardrobe_enums.dart';

/// Interactive tactile card for wardrobe occasion contexts in onboarding.
class OccasionContextCard extends StatelessWidget {
  const OccasionContextCard({
    super.key,
    required this.occasion,
    required this.title,
    required this.contextVibe,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final WardrobeOccasion occasion;
  final String title;
  final String contextVibe;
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
            color: isSelected
                ? AppColors.primaryCanvas
                : AppColors.secondarySurface,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isSelected
                  ? AppColors.deepLuxuryAccent
                  : AppColors.hairlineDivider,
              width: isSelected ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepLuxuryAccent.withValues(
                  alpha: isSelected ? 0.05 : 0.02,
                ),
                blurRadius: isSelected ? 12 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Minimalist Square Icon Pill
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.aiSlate
                      : AppColors.canvasLight,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isSelected
                      ? AppColors.acidVolt
                      : AppColors.secondaryMutedText,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Minimalist Square Vibe Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.subtleBorder.withValues(alpha: 0.35)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            contextVibe.toUpperCase(),
                            style: AppType.label(
                              size: 9,
                              weight: FontWeight.w700,
                              color: isSelected
                                  ? AppColors.primaryInkLight
                                  : AppColors.secondaryMutedText,
                              tracking: 1.2,
                            ),
                          ),
                        ),
                        // [SELECTED] Badge in JetBrains Mono
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.aiSlate,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Text(
                              '[SELECTED]',
                              style: AppType.label(
                                size: 9,
                                weight: FontWeight.w700,
                                tracking: 0.8,
                                color: AppColors.acidVolt,
                              ),
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(2),
                              border: Border.all(
                                color: AppColors.subtleBorder.withValues(alpha: 0.6),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              '+ ADD',
                              style: AppType.label(
                                size: 8.5,
                                weight: FontWeight.w500,
                                tracking: 0.8,
                                color: AppColors.secondaryMutedText,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: AppType.body(
                        15,
                        weight: FontWeight.w700,
                        color: AppColors.primaryInkLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: AppType.body(
                        12,
                        color: AppColors.secondaryMutedText,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

