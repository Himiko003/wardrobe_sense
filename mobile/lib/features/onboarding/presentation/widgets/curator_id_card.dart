import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../wardrobe/data/models/wardrobe_enums.dart';

/// 3D Interactive Curator Identity Pass featuring perspective tilt,
/// travelling specular glare, and live reactive user data.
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

    return TiltCard(
      maxAngle: 0.28,
      perspective: 0.0012,
      glare: true,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.pureWhite,
          border: Border.all(
            color: AppColors.subtleBorder,
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.softBlack.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Holographic Background Geometric Grid Lines
            Positioned(
              right: -30,
              bottom: -30,
              child: Opacity(
                opacity: 0.04,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.softBlack, width: 2),
                  ),
                  child: Center(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.softBlack, width: 2),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Card Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.oliveGrey,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'WARDROBE SENSE // ATELIER PASS',
                            style: AppType.label(
                              size: 10,
                              weight: FontWeight.w700,
                              color: AppColors.softBlack,
                              tracking: 2.0,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warmIvory,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.subtleBorder),
                        ),
                        child: Text(
                          'WS·2026',
                          style: AppType.label(
                            size: 9,
                            weight: FontWeight.w700,
                            color: AppColors.mutedTaupe,
                            tracking: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Center: Curator Name
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CURATOR / IDENTITY',
                        style: AppType.label(
                          size: 9,
                          color: AppColors.mutedText,
                          tracking: 1.8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        effectiveName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.display(
                          24,
                          color: AppColors.softBlack,
                        ),
                      ),
                    ],
                  ),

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
                              children: selectedStyles.take(3).map((s) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.warmIvory,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: AppColors.subtleBorder,
                                    ),
                                  ),
                                  child: Text(
                                    _formatEnumName(s.name).toUpperCase(),
                                    style: AppType.label(
                                      size: 8.5,
                                      weight: FontWeight.w700,
                                      color: AppColors.softBlack,
                                      tracking: 0.8,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          // Color Palette Gems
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
                                      color: AppColors.subtleBorder,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'AI PROTOCOL: ACTIVE',
                            style: AppType.label(
                              size: 8.5,
                              weight: FontWeight.w600,
                              color: AppColors.mutedText,
                              tracking: 1.2,
                            ),
                          ),
                          Text(
                            'INTERACTIVE ATELIER PASS',
                            style: AppType.label(
                              size: 8,
                              weight: FontWeight.w500,
                              color: AppColors.inkFaint,
                              tracking: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

