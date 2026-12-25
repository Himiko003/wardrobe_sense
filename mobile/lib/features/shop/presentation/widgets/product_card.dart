import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../data/models/product_model.dart';
import '../../data/models/product_variant_model.dart';
import '../providers/shop_providers.dart';
import 'guest_auth_prompt.dart';

/// Thin Riverpod-connected wrapper around the canonical [ProductCardView].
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

    final brandOrCategory = (product.brand?.name != null &&
            product.brand!.name.trim().isNotEmpty)
        ? product.brand!.name
        : product.category?.name;

    final inStock = product.variants.isEmpty ||
        product.variants.any((v) => v.isPurchasable);

    return ProductCardView(
      name: product.name,
      formattedPrice: product.formattedPrice,
      formattedCompareAtPrice: product.formattedCompareAtPrice,
      imageUrl: product.primaryImageUrl,
      brandName: brandOrCategory,
      compatibilityScore: product.compatibilityScore,
      isWishlisted: isWishlisted,
      inStock: inStock,
      heroTag: 'product-image-${product.id}',
      onTap: onTap,
      onWishlistTap: () async {
        if (!ensureAuthenticatedOrPromptLogin(
          context,
          ref,
          message: 'Sign in to save items to your wishlist.',
        )) {
          return;
        }
        try {
          await ref
              .read(wishlistNotifierProvider.notifier)
              .toggleWishlist(product);
        } catch (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Could not update wishlist. Please try again.'),
              ),
            );
          }
        }
      },
    );
  }
}
