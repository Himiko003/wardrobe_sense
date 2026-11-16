import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/network/image_url_resolver.dart';
import '../../design/tokens/app_colors.dart';
import '../../features/stylist/data/models/outfit_recommendation_model.dart';
import '../../features/stylist/data/models/saved_outfit_model.dart';
import 'badge.dart' as editorial_badge;

/// Represents an item displayed in an [OutfitCard].
class OutfitCardItem {
  const OutfitCardItem({
    required this.name,
    required this.category,
    this.imageUrl,
    this.brand,
    this.primaryColor,
  });

  final String name;
  final String category;
  final String? imageUrl;
  final String? brand;
  final String? primaryColor;
}

/// Luxury Editorial Outfit Card.
///
/// Magazine-style presentation of curated looks featuring:
/// - Cormorant Garamond editorial headline
/// - Overline metadata in tracked-out DM Mono
/// - Soft Mist Sage (#E6ECE8) AI match badge with Deep Olive (#233329) text
/// - Photography composition on Oatmeal / Warm Stone (#F2EFE9) canvases
/// - Generous whitespace and botanical hairline borders (#DCE2DD)
class OutfitCard extends StatelessWidget {
  const OutfitCard({
    super.key,
    required this.title,
    this.eyebrow,
    this.matchScore,
    this.explanation,
    this.items = const [],
    this.onTap,
    this.onPrimaryAction,
    this.primaryActionLabel = 'WEAR LOOK',
    this.onSecondaryAction,
    this.secondaryActionLabel,
    this.isSaved = false,
    this.onSaveToggle,
  });

  /// Factory constructor from [OutfitRecommendationModel]
  factory OutfitCard.fromRecommendation({
    Key? key,
    required OutfitRecommendationModel outfit,
    int? lookIndex,
    int? totalLooks,
    VoidCallback? onTap,
    VoidCallback? onWear,
    VoidCallback? onSave,
    bool isSaved = false,
  }) {
    final title = 'Look ${lookIndex != null ? lookIndex + 1 : 1}';
    final eyebrow = totalLooks != null
        ? 'CURATED LOOK • ${lookIndex != null ? lookIndex + 1 : 1} OF $totalLooks'
        : 'CURATED LOOK';

    return OutfitCard(
      key: key,
      title: title,
      eyebrow: eyebrow,
      matchScore: outfit.score.round(),
      explanation: outfit.explanation,
      items: outfit.items
          .map((i) => OutfitCardItem(
                name: i.name,
                category: i.category,
                imageUrl: i.imageUrl,
                primaryColor: i.primaryColor,
              ))
          .toList(),
      onTap: onTap,
      onPrimaryAction: onWear,
      primaryActionLabel: 'WEAR LOOK',
      isSaved: isSaved,
      onSaveToggle: onSave,
    );
  }

  /// Factory constructor from [SavedOutfitModel]
  factory OutfitCard.fromSaved({
    Key? key,
    required SavedOutfitModel outfit,
    VoidCallback? onTap,
    VoidCallback? onWear,
    VoidCallback? onDelete,
  }) {
    return OutfitCard(
      key: key,
      title: outfit.name ?? 'Custom Ensemble',
      eyebrow: outfit.occasion != null
          ? outfit.occasion!.toUpperCase()
          : 'ARCHIVED LOOK',
      matchScore: outfit.score?.round(),
      explanation: outfit.explanation,
      items: outfit.items
          .map((i) => OutfitCardItem(
                name: i.name,
                category: i.category,
                imageUrl: i.imageUrl,
                primaryColor: i.primaryColor,
              ))
          .toList(),
      onTap: onTap,
      onPrimaryAction: onWear,
      primaryActionLabel: 'WEAR TODAY',
      onSecondaryAction: onDelete,
      secondaryActionLabel: 'REMOVE',
      isSaved: true,
    );
  }

  final String title;
  final String? eyebrow;
  final int? matchScore;
  final String? explanation;
  final List<OutfitCardItem> items;
  final VoidCallback? onTap;
  final VoidCallback? onPrimaryAction;
  final String primaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final String? secondaryActionLabel;
  final bool isSaved;
  final VoidCallback? onSaveToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas, // #FBF9F5
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.hairlineDivider, // #DCE2DD
          width: 1.0,
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Overline, Title, and Match Score
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (eyebrow != null) ...[
                      Text(
                        eyebrow!.toUpperCase(),
                        style: GoogleFonts.dmMono(
                          fontSize: 10,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      title,
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        height: 1.08,
                        letterSpacing: -0.3,
                        color: AppColors.primaryTypographyInk,
                      ),
                    ),
                  ],
                ),
              ),
              if (matchScore != null) ...[
                const SizedBox(width: 12),
                editorial_badge.Badge.matchScore(matchScore!),
              ],
              if (onSaveToggle != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onSaveToggle,
                  icon: Icon(
                    isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    size: 20,
                    color: isSaved
                        ? AppColors.primaryBrandAccent
                        : AppColors.secondaryMutedText,
                  ),
                ),
              ],
            ],
          ),

          if (explanation != null && explanation!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              explanation!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                height: 1.45,
                color: AppColors.secondaryMutedText,
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Horizontal Garment Gallery
          if (items.isNotEmpty) ...[
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final resolvedUrl = resolveImageUrl(item.imageUrl);

                  return Container(
                    width: 84,
                    decoration: BoxDecoration(
                      color: AppColors.secondarySurface, // #F2EFE9
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: AppColors.hairlineDivider,
                        width: 0.8,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (resolvedUrl != null)
                          AppNetworkImage(
                            rawUrl: resolvedUrl,
                            fit: BoxFit.cover,
                            placeholder: Center(
                              child: Icon(
                                Icons.checkroom_outlined,
                                size: 20,
                                color: AppColors.secondaryMutedText,
                              ),
                            ),
                          )
                        else
                          Center(
                            child: Icon(
                              Icons.checkroom_outlined,
                              size: 20,
                              color: AppColors.secondaryMutedText,
                            ),
                          ),
                        // Tiny category tag on bottom
                        Positioned(
                          left: 4,
                          right: 4,
                          bottom: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryCanvas.withValues(alpha: 0.90),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Text(
                              item.category.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.dmMono(
                                fontSize: 7.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.6,
                                color: AppColors.deepLuxuryAccent,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Action row
          if (onPrimaryAction != null || onSecondaryAction != null)
            Row(
              children: [
                if (onPrimaryAction != null)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onPrimaryAction,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepLuxuryAccent,
                        foregroundColor: AppColors.primaryCanvas,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: Text(
                        primaryActionLabel.toUpperCase(),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                if (onSecondaryAction != null && secondaryActionLabel != null) ...[
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: onSecondaryAction,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.deepLuxuryAccent,
                      side: const BorderSide(color: AppColors.hairlineDivider),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    child: Text(
                      secondaryActionLabel!.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
