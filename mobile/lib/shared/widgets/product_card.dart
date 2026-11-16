import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/network/image_url_resolver.dart';
import '../../design/tokens/app_colors.dart';

/// Luxury Editorial Product Card.
///
/// Features:
/// - Oatmeal / Warm Stone card background (#F2EFE9)
/// - 1px subtle botanical hairline border (#DCE2DD)
/// - Generous photography-first frame with zero heavy drop shadows
/// - AI Compatibility stamp in Soft Mist Sage (#E6ECE8) & Deep Olive (#233329)
/// - Editorial typography: DM Mono brand & price, Plus Jakarta Sans name
/// - Minimalist wishlist toggle
class ProductCardView extends StatelessWidget {
  const ProductCardView({
    super.key,
    required this.name,
    required this.formattedPrice,
    this.formattedCompareAtPrice,
    this.imageUrl,
    this.brandName,
    this.compatibilityScore,
    this.isWishlisted = false,
    this.onTap,
    this.onWishlistTap,
    this.heroTag,
  });

  final String name;
  final String formattedPrice;
  final String? formattedCompareAtPrice;
  final String? imageUrl;
  final String? brandName;
  final int? compatibilityScore;
  final bool isWishlisted;
  final VoidCallback? onTap;
  final VoidCallback? onWishlistTap;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = resolveImageUrl(imageUrl);

    Widget imageWidget = resolvedUrl != null
        ? AppNetworkImage(
            rawUrl: resolvedUrl,
            fit: BoxFit.cover,
            placeholder: _buildPlaceholder(),
          )
        : _buildPlaceholder();

    if (heroTag != null) {
      imageWidget = Hero(tag: heroTag!, child: imageWidget);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image frame with Oatmeal canvas & botanical border
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.secondarySurface, // #F2EFE9 (Oatmeal / Warm Stone)
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: AppColors.hairlineDivider, // 1px border #DCE2DD
                        width: 1.0,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: imageWidget,
                  ),

                  // AI Compatibility Match Badge (Top Left - Warm Ivory Translucent Pill)
                  if (compatibilityScore != null && compatibilityScore! > 60)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryCanvas.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(
                            color: AppColors.hairlineDivider,
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryBrandAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '$compatibilityScore% WARDROBE MATCH',
                              style: GoogleFonts.dmMono(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                                color: AppColors.deepLuxuryAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Minimal Wishlist Button (Top Right)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: onWishlistTap,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.primaryCanvas.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.hairlineDivider,
                            width: 0.8,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            isWishlisted
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 15,
                            color: isWishlisted
                                ? AppColors.primaryBrandAccent
                                : AppColors.deepLuxuryAccent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Brand tag in uppercase tracked-out DM Mono
            SizedBox(
              height: 14,
              child: Text(
                (brandName != null && brandName!.trim().isNotEmpty)
                    ? brandName!.toUpperCase()
                    : 'ATELIER',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmMono(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondaryMutedText,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 3),

            // Product name in Plus Jakarta Sans
            SizedBox(
              height: 18,
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryTypographyInk,
                ),
              ),
            ),
            const SizedBox(height: 4),

            // Price & CompareAtPrice in DM Mono
            SizedBox(
              height: 16,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formattedPrice,
                      style: GoogleFonts.dmMono(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepLuxuryAccent,
                        letterSpacing: 0.8,
                      ),
                    ),
                    if (formattedCompareAtPrice != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        formattedCompareAtPrice!,
                        style: GoogleFonts.dmMono(
                          fontSize: 10.5,
                          color: AppColors.secondaryMutedText,
                          letterSpacing: 0.5,
                        ).copyWith(
                          decoration: TextDecoration.lineThrough,
                          decorationColor: AppColors.secondaryMutedText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.secondarySurface,
      child: Center(
        child: Icon(
          Icons.shopping_bag_outlined,
          color: AppColors.secondaryMutedText.withValues(alpha: 0.6),
          size: 24,
        ),
      ),
    );
  }
}

