import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../data/models/product_model.dart';
import '../providers/shop_providers.dart';

class ProductCard extends ConsumerWidget {
  const ProductCard({
    required this.product,
    this.onTap,
    this.compact = false,
    super.key,
  });

  final ProductModel product;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWishlisted = ref.watch(wishlistNotifierProvider).maybeWhen(
          data: (items) => items.any((i) => i.productId == product.id),
          orElse: () => product.isWishlisted,
        );

    final score = product.compatibilityScore;

    return Pressable(
      onTap: onTap,
      scale: 0.97,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image container with wishlist button and compatibility badge
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: AppColors.hairlineDivider,
                      width: 1.0,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Hero(
                    tag: 'product-image-${product.id}',
                    child: AppNetworkImage(
                      rawUrl: product.primaryImageUrl,
                      fit: BoxFit.cover,
                      placeholder: Container(
                        color: AppColors.secondarySurface,
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            color: AppColors.secondaryMutedText,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Translucent Warm Ivory AI Compatibility Pill
                if (score != null && score > 60)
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
                            '$score% WARDROBE MATCH',
                            style: AppType.label(
                              size: 8.5,
                              weight: FontWeight.w700,
                              tracking: 1.0,
                              color: AppColors.deepLuxuryAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Wishlist Toggle Button
                Positioned(
                  top: 8,
                  right: 8,
                  child: Pressable(
                    onTap: () {
                      ref
                          .read(wishlistNotifierProvider.notifier)
                          .toggleWishlist(product);
                    },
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

          // Brand tag
          SizedBox(
            height: 14,
            child: Text(
              (product.brand?.name != null &&
                      product.brand!.name.trim().isNotEmpty)
                  ? product.brand!.name.toUpperCase()
                  : (product.category?.name != null &&
                          product.category!.name.trim().isNotEmpty)
                      ? product.category!.name.toUpperCase()
                      : 'ATELIER',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.label(
                size: 9.5,
                weight: FontWeight.w600,
                color: AppColors.secondaryMutedText,
                tracking: 1.2,
              ),
            ),
          ),

          const SizedBox(height: 3),

          // Name
          SizedBox(
            height: 18,
            child: Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.body(
                13.5,
                weight: FontWeight.w600,
                color: AppColors.primaryInkLight,
              ),
            ),
          ),

          const SizedBox(height: 4),

          // Price & Discount in JetBrains Mono
          SizedBox(
            height: 16,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    product.formattedPrice,
                    style: AppType.label(
                      size: 12.5,
                      weight: FontWeight.w700,
                      color: AppColors.deepLuxuryAccent,
                      tracking: 0.8,
                    ),
                  ),
                  if (product.formattedCompareAtPrice != null) ...[
                    const SizedBox(width: 6),
                    Text(
                      product.formattedCompareAtPrice!,
                      style: AppType.label(
                        size: 10.5,
                        color: AppColors.secondaryMutedText,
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
    );
  }
}
