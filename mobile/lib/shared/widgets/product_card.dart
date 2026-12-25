import 'package:flutter/material.dart';

import '../../core/network/image_url_resolver.dart';
import '../../design/design.dart';

/// Canonical Light Sage Luxury Editorial Product Card.
///
/// Serves both catalog and wishlist grids cleanly with keyboard focus
/// navigation (`Pressable`), accessible 44x44 wishlist toggle, readable
/// typography, and zero decorative status dots.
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
    this.inStock = true,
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
  final bool inStock;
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

    return Pressable(
      semanticLabel: '$name, $formattedPrice',
      focusRadius: AppRadius.xs,
      scale: 0.985,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 3 / 4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    border: Border.all(
                      color: AppColors.hairlineDivider,
                      width: 1.0,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: imageWidget,
                ),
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
                        color: AppColors.primaryCanvas.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                        border: Border.all(
                          color: AppColors.controlBorder,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        '$compatibilityScore% MATCH',
                        style: AppType.label(
                          size: 10.5,
                          weight: FontWeight.w700,
                          tracking: 0.7,
                          color: AppColors.deepLuxuryAccent,
                        ),
                      ),
                    ),
                  ),
                if (onWishlistTap != null)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Tooltip(
                      message: isWishlisted
                          ? 'Remove $name from wishlist'
                          : 'Add $name to wishlist',
                      child: Pressable(
                        semanticLabel: isWishlisted
                            ? 'Remove $name from wishlist'
                            : 'Add $name to wishlist',
                        focusRadius: AppRadius.pill,
                        onTap: onWishlistTap,
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.primaryCanvas
                                    .withValues(alpha: 0.94),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.controlBorder,
                                  width: 0.9,
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  isWishlisted
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 16,
                                  color: isWishlisted
                                      ? AppColors.sageInk
                                      : AppColors.deepLuxuryAccent,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (!inStock)
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTypographyInk
                            .withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: Text(
                        'SOLD OUT',
                        style: AppType.label(
                          size: 10.5,
                          weight: FontWeight.w700,
                          tracking: 0.7,
                          color: AppColors.primaryCanvas,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            (brandName != null && brandName!.trim().isNotEmpty)
                ? brandName!.toUpperCase()
                : 'CATALOG',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.label(
              size: 10.5,
              weight: FontWeight.w600,
              color: AppColors.secondaryMutedText,
              tracking: 0.9,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppType.body(
              13.5,
              weight: FontWeight.w600,
              height: 1.28,
              color: AppColors.primaryTypographyInk,
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  formattedPrice,
                  style: AppType.label(
                    size: 12.5,
                    weight: FontWeight.w700,
                    color: AppColors.deepLuxuryAccent,
                    tracking: 0.5,
                  ),
                ),
                if (formattedCompareAtPrice != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    formattedCompareAtPrice!,
                    style: AppType.label(
                      size: 11,
                      color: AppColors.secondaryMutedText,
                      tracking: 0.3,
                    ).copyWith(
                      decoration: TextDecoration.lineThrough,
                      decorationColor: AppColors.secondaryMutedText,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.secondarySurface,
      child: Center(
        child: Icon(
          Icons.shopping_bag_outlined,
          color: AppColors.secondaryMutedText.withValues(alpha: 0.7),
          size: 24,
        ),
      ),
    );
  }
}
