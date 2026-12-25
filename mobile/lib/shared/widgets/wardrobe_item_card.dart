import 'package:flutter/material.dart';

import '../../core/network/image_url_resolver.dart';
import '../../design/design.dart';
import '../../features/wardrobe/data/models/wardrobe_item_model.dart';
import 'badge.dart' as editorial_badge;

/// Light Sage Luxury Editorial Wardrobe Item Card.
///
/// Frames garment imagery in a consistent 3:4 aspect ratio on Warm Linen
/// (`#F2EFE9`) with clear hierarchy, keyboard focus support, and no duplicate
/// category labels or non-functional interactive controls.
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
    final secondaryDetail = (brand != null && brand!.trim().isNotEmpty)
        ? brand!.trim()
        : (primaryColor != null && primaryColor!.trim().isNotEmpty)
            ? primaryColor!.trim()
            : 'Wardrobe';

    return Pressable(
      semanticLabel: name,
      focusRadius: AppRadius.xs,
      scale: 0.985,
      onTap: onTap,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          canRequestFocus: false,
          onTap: onTap,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
          AspectRatio(
            aspectRatio: 3 / 4,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(AppRadius.xs),
                border: Border.all(
                  color: AppColors.hairlineDivider,
                  width: 0.9,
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
                  if (categoryName != null && categoryName!.trim().isNotEmpty)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: editorial_badge.Badge(
                        label: categoryName!.toUpperCase(),
                        variant: editorial_badge.BadgeVariant.sage,
                      ),
                    ),
                  if (onFavoriteTap != null)
                    Positioned(
                      top: 2,
                      right: 2,
                      child: Tooltip(
                        message: isFavorite
                            ? 'Remove $name from favorites'
                            : 'Mark $name as favorite',
                        child: Pressable(
                          semanticLabel: isFavorite
                              ? 'Remove $name from favorites'
                              : 'Mark $name as favorite',
                          focusRadius: AppRadius.pill,
                          onTap: onFavoriteTap,
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Center(
                              child: _FavoriteCircle(isFavorite: isFavorite),
                            ),
                          ),
                        ),
                      ),
                    )
                  else if (isFavorite)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _FavoriteCircle(isFavorite: true),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppType.body(
              13.5,
              weight: FontWeight.w600,
              color: AppColors.primaryTypographyInk,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  secondaryDetail.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.label(
                    size: 10.5,
                    tracking: 0.7,
                    color: AppColors.secondaryMutedText,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${wearCount}x worn',
                style: AppType.label(
                  size: 10.5,
                  tracking: 0.4,
                  weight: FontWeight.w600,
                  color: AppColors.sageInk,
                ),
              ),
            ],
          ),
            ],
          ),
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
          color: AppColors.sageInk.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

class _FavoriteCircle extends StatelessWidget {
  const _FavoriteCircle({required this.isFavorite});

  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primaryCanvas.withValues(alpha: 0.94),
        border: Border.all(
          color: AppColors.controlBorder,
          width: 0.9,
        ),
      ),
      child: Center(
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: 14,
          color: isFavorite
              ? AppColors.deepLuxuryAccent
              : AppColors.secondaryMutedText,
        ),
      ),
    );
  }
}
