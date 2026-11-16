import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/network/image_url_resolver.dart';
import '../../design/tokens/app_colors.dart';
import '../../features/wardrobe/data/models/wardrobe_item_model.dart';
import 'badge.dart' as editorial_badge;

/// Wardrobe Sense — Light Sage Green Luxury Editorial Wardrobe Item Card.
///
/// Design Specifications:
/// - Zero card drop shadows and zero heavy borders.
/// - Garment photography framed in a tall 3:4 aspect ratio Warm Stone container (#F2EFE9).
/// - Typography neatly aligned left below the image:
///   * Item Name in Plus Jakarta Sans Medium (#1C1D1B)
///   * Category & Wear Count in muted sage-gray (#686E66)
/// - Soft Mist Sage (#E6ECE8) category badge & Deep Olive (#233329) accents
class WardrobeItemCard extends StatelessWidget {
  const WardrobeItemCard({
    super.key,
    required this.name,
    this.imageUrl,
    this.categoryName,
    this.brand,
    this.primaryColor,
    this.wearCount = 0,
    this.isFavorite = false,
    this.onTap,
    this.onFavoriteTap,
  });

  /// Convenience constructor from [WardrobeItemModel]
  factory WardrobeItemCard.fromModel({
    Key? key,
    required WardrobeItemModel item,
    VoidCallback? onTap,
    VoidCallback? onFavoriteTap,
  }) {
    String? rawUrl;
    if (item.images.isNotEmpty) {
      final img = item.images.first;
      rawUrl = (img.url != null && img.url!.trim().isNotEmpty)
          ? img.url
          : img.objectKey;
    }

    return WardrobeItemCard(
      key: key,
      name: item.name,
      imageUrl: rawUrl,
      categoryName: item.category.name,
      brand: item.brand,
      primaryColor: item.primaryColor,
      wearCount: item.wearCount,
      isFavorite: item.isFavorite,
      onTap: onTap,
      onFavoriteTap: onFavoriteTap,
    );
  }

  final String name;
  final String? imageUrl;
  final String? categoryName;
  final String? brand;
  final String? primaryColor;
  final int wearCount;
  final bool isFavorite;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = resolveImageUrl(imageUrl);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Tall 3:4 Aspect Ratio Warm Stone Container (#F2EFE9)
            AspectRatio(
              aspectRatio: 3 / 4,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.secondarySurface, // #F2EFE9 Warm Stone
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(
                    color: AppColors.hairlineDivider, // 1px subtle botanical border #DCE2DD
                    width: 0.8,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    resolvedUrl != null
                        ? AppNetworkImage(
                            rawUrl: resolvedUrl,
                            fit: BoxFit.cover,
                            placeholder: _buildImagePlaceholder(),
                          )
                        : _buildImagePlaceholder(),

                    // Category Badge in Soft Mist Sage (Top Left)
                    if (categoryName != null && categoryName!.isNotEmpty)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: editorial_badge.Badge(
                          label: categoryName!.toUpperCase(),
                          variant: editorial_badge.BadgeVariant.sage,
                        ),
                      ),

                    // Favorite Heart Button (Top Right)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: onFavoriteTap,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryCanvas.withValues(alpha: 0.94),
                            border: Border.all(
                              color: AppColors.hairlineDivider,
                              width: 0.8,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 13,
                              color: isFavorite
                                  ? AppColors.deepLuxuryAccent
                                  : AppColors.secondaryMutedText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Typography neatly aligned left below the image
            // Item Name in Plus Jakarta Sans Medium
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: AppColors.primaryTypographyInk,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 2),

            // Category & Wear Count in muted sage-gray (#686E66)
            Row(
              children: [
                Expanded(
                  child: Text(
                    (categoryName != null && categoryName!.isNotEmpty)
                        ? ((brand != null && brand!.trim().isNotEmpty)
                            ? '${brand!.toUpperCase()} • ${categoryName!.toUpperCase()}'
                            : categoryName!.toUpperCase())
                        : ((brand != null && brand!.trim().isNotEmpty)
                            ? brand!.toUpperCase()
                            : (primaryColor != null
                                ? primaryColor!.toUpperCase()
                                : 'ATELIER')),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmMono(
                      fontSize: 8.5,
                      letterSpacing: 0.8,
                      color: AppColors.secondaryMutedText, // muted sage-gray
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'WORN ${wearCount}X',
                  style: GoogleFonts.dmMono(
                    fontSize: 8.5,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryMutedText, // muted sage-gray
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.secondarySurface,
      child: Center(
        child: Icon(
          Icons.checkroom_outlined,
          size: 28,
          color: AppColors.primaryBrandAccent.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}
