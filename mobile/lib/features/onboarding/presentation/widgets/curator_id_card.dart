import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../wardrobe/data/models/wardrobe_enums.dart';

/// Editorial style profile summary card showing the user's selected
/// display name, aesthetics, and color palette live during onboarding.
class CuratorIdCard extends StatelessWidget {
  const CuratorIdCard({
    super.key,
    required this.displayName,
    required this.selectedStyles,
    required this.selectedColors,
    required this.selectedOccasions,
  });

  final String displayName;
  final List<WardrobeStyle> selectedStyles;
  final List<Color> selectedColors;
  final List<WardrobeOccasion> selectedOccasions;

  String _formatEnumName(String name) {
    final result = name.replaceAllMapped(
      RegExp(r'([A-Z])'),
      (match) => ' ${match.group(0)}',
    );
    return result[0].toUpperCase() + result.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final effectiveName = displayName.trim().isEmpty
        ? 'FASHION ARCHIVIST'
        : displayName.trim().toUpperCase();

    return Container(
      constraints: const BoxConstraints(minHeight: 196),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xs),
        color: AppColors.secondarySurface,
        border: Border.all(
          color: AppColors.hairlineDivider,
          width: 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'WARDROBE SENSE',
                  style: AppType.label(
                    size: 10,
                    weight: FontWeight.w700,
                    color: AppColors.sageInk,
                    tracking: 1.8,
                  ),
                ),
                Text(
                  'STYLE PROFILE',
                  style: AppType.label(
                    size: 9.5,
                    weight: FontWeight.w600,
                    color: AppColors.secondaryMutedText,
                    tracking: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Center: Display Name
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PROFILE NAME',
                  style: AppType.label(
                    size: 9.5,
                    color: AppColors.secondaryMutedText,
                    tracking: 1.6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  effectiveName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.display(
                    26,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Bottom Row: Styles & Color Palette Dots
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Style Badges
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: selectedStyles.take(3).map((s) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryCanvas,
                              borderRadius: BorderRadius.circular(AppRadius.xs),
                              border: Border.all(
                                color: AppColors.hairlineDivider,
                              ),
                            ),
                            child: Text(
                              _formatEnumName(s.name).toUpperCase(),
                              style: AppType.label(
                                size: 9,
                                weight: FontWeight.w700,
                                color: AppColors.deepLuxuryAccent,
                                tracking: 0.8,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    // Color Palette Dots
                    Row(
                      children: selectedColors.take(5).map((color) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 4.0),
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color,
                              border: Border.all(
                                color: AppColors.hairlineDivider,
                                width: 1.2,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                if (selectedOccasions.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    '${selectedOccasions.length} everyday contexts configured',
                    style: AppType.body(
                      12,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

