import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../data/models/product_model.dart';
import '../../data/models/product_variant_model.dart';
import '../providers/shop_providers.dart';
import '../widgets/guest_auth_prompt.dart';
import '../widgets/product_compatibility_section.dart';
import '../widgets/product_reviews_section.dart';
import '../widgets/product_variant_selector.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({
    required this.idOrSlug,
    super.key,
  });

  final String idOrSlug;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  final PageController _imagePageController = PageController();
  int _activeImageIndex = 0;
  String? _selectedVariantId;
  bool _isAddingToBag = false;

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  void _ensureInitialVariant(ProductModel product) {
    if (_selectedVariantId != null || product.variants.isEmpty) return;

    final sorted = sortProductVariants(product.variants);
    final firstAvailable = sorted.firstWhere(
      (v) => v.isPurchasable,
      orElse: () => sorted.first,
    );
    _selectedVariantId = firstAvailable.id;
  }

  String _effectivePriceText(
    ProductModel product,
    ProductVariantModel? selectedVariant,
  ) {
    final override = selectedVariant?.parsedPriceOverride;
    if (override != null && override > 0) {
      return product.formatPrice(override);
    }
    return product.formattedPrice;
  }

  Future<void> _handleAddToBag(
    BuildContext context,
    ProductModel product,
    ProductVariantModel? selectedVariant,
  ) async {
    if (!ensureAuthenticatedOrPromptLogin(
      context,
      ref,
      message: 'Sign in to add items to your bag.',
    )) {
      return;
    }
    if (_isAddingToBag) return;
    HapticFeedback.mediumImpact();

    final variant = selectedVariant ?? product.variants.firstOrNull;
    if (variant == null || !variant.isPurchasable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an available size.'),
          backgroundColor: AppColors.deepLuxuryAccent,
        ),
      );
      return;
    }

    setState(() => _isAddingToBag = true);
    try {
      await ref.read(cartNotifierProvider.notifier).addItem(
            productId: product.id,
            variantId: variant.id,
            quantity: 1,
          );

      if (context.mounted) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.removeCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            persist: false,
            duration: const Duration(seconds: 3),
            content: Text(
              'Added "${product.name}" (Size ${variant.size}) to bag.',
              style: AppType.body(14, color: AppColors.primaryCanvas),
            ),
            backgroundColor: AppColors.deepLuxuryAccent,
            action: SnackBarAction(
              label: 'VIEW BAG',
              textColor: AppColors.sageSurfaceTint,
              onPressed: () {
                messenger.removeCurrentSnackBar();
                context.push('/cart');
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add to bag: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAddingToBag = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.idOrSlug));

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        return Scaffold(
          backgroundColor: AppColors.primaryCanvas,
          extendBodyBehindAppBar: !isDesktop,
          appBar: AppBar(
            backgroundColor:
                isDesktop ? AppColors.primaryCanvas : Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leadingWidth: 64,
            leading: EditorialBackButton(
              onPressed: () => context.pop(),
            ),
            actions: [
              productAsync.maybeWhen(
                data: (product) {
                  final isWishlisted =
                      ref.watch(wishlistNotifierProvider).maybeWhen(
                            data: (items) => items.any(
                              (i) => i.productId == product.id,
                            ),
                            orElse: () => product.isWishlisted,
                          );

                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Tooltip(
                      message: context.l10n.wishlistTooltip,
                      child: Pressable(
                        semanticLabel: isWishlisted
                            ? 'Remove from wishlist'
                            : 'Save to wishlist',
                        focusRadius: AppRadius.pill,
                        onTap: () async {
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
                                  content: Text(
                                    'Could not update wishlist. Please try again.',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color:
                                AppColors.primaryCanvas.withValues(alpha: 0.94),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.controlBorder,
                              width: 0.9,
                            ),
                          ),
                          child: Icon(
                            isWishlisted
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isWishlisted
                                ? AppColors.sageInk
                                : AppColors.deepLuxuryAccent,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
            ],
          ),
          body: productAsync.when(
            data: (product) =>
                _buildProductContent(context, product, isDesktop: isDesktop),
            loading: () => const Center(
              child: LoadingState(message: 'Loading piece details...'),
            ),
            error: (error, _) => Center(
              child: ErrorState(
                title: 'Unable to load product',
                message: error.toString(),
                onRetry: () =>
                    ref.refresh(productDetailProvider(widget.idOrSlug)),
              ),
            ),
          ),
          bottomNavigationBar: isDesktop
              ? null
              : productAsync.maybeWhen(
                  data: (product) => _buildBottomActionBar(context, product),
                  orElse: () => null,
                ),
        );
      },
    );
  }

  Widget _buildProductContent(
    BuildContext context,
    ProductModel product, {
    required bool isDesktop,
  }) {
    _ensureInitialVariant(product);

    final selectedVariant = product.variants
        .where((v) => v.id == _selectedVariantId)
        .firstOrNull;

    final images = product.images.isNotEmpty
        ? product.images
            .map((img) => resolveImageUrl(img.imageUrl) ?? img.imageUrl)
            .toList(growable: false)
        : [product.primaryImageUrl];

    final gallery = _ProductImageGallery(
      productId: product.id,
      images: images,
      pageController: _imagePageController,
      activeIndex: _activeImageIndex,
      showTopScrim: !isDesktop,
      aspectRatio: isDesktop ? 3 / 3.6 : 3 / 3.5,
      onPageChanged: (index) => setState(() => _activeImageIndex = index),
      onThumbnailTap: (index) {
        _imagePageController.animateToPage(
          index,
          duration: AppMotion.fast,
          curve: AppMotion.expoOut,
        );
      },
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.brand != null)
          Text(
            product.brand!.name.toUpperCase(),
            style: AppType.label(
              size: 11,
              tracking: 1.4,
              weight: FontWeight.w700,
              color: AppColors.secondaryMutedText,
            ),
          ),
        const SizedBox(height: 6),
        Text(
          product.name,
          style: AppType.heading(isDesktop ? 36 : 32, weight: FontWeight.w600, color: AppColors.primaryTypographyInk, letterSpacing: -0.4, height: 1.1),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Wrap(
                spacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _effectivePriceText(product, selectedVariant),
                    style: AppType.body(21, weight: FontWeight.w700, color: AppColors.deepLuxuryAccent),
                  ),
                  if (product.formattedCompareAtPrice != null)
                    Text(
                      product.formattedCompareAtPrice!,
                      style: AppType.label(
                        size: 13,
                        color: AppColors.secondaryMutedText,
                        tracking: 0.4,
                      ).copyWith(
                        decoration: TextDecoration.lineThrough,
                        decorationColor: AppColors.secondaryMutedText,
                      ),
                    ),
                ],
              ),
            ),
            if (product.rating > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondarySurface,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  border: Border.all(
                    color: AppColors.hairlineDivider,
                    width: 0.9,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 15,
                      color: AppColors.deepLuxuryAccent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: AppType.label(
                        size: 11.5,
                        weight: FontWeight.w700,
                        color: AppColors.deepLuxuryAccent,
                        tracking: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        ProductVariantSelector(
          variants: product.variants,
          selectedVariantId: _selectedVariantId,
          defaultColor: product.primaryColor,
          onVariantSelected: (variant) {
            setState(() => _selectedVariantId = variant.id);
          },
        ),
        if (isDesktop) ...[
          const SizedBox(height: 22),
          _buildDesktopPurchaseRow(context, product, selectedVariant),
        ],
        const SizedBox(height: 28),
        ProductCompatibilitySection(product: product),
        const SizedBox(height: 28),
        Text(
          'ABOUT THIS PIECE',
          style: AppType.label(
            size: 11,
            weight: FontWeight.w700,
            tracking: 1.3,
            color: AppColors.secondaryMutedText,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          product.description,
          style: AppType.body(14, color: AppColors.primaryTypographyInk, height: 1.6),
        ),
        const SizedBox(height: 20),
        _SpecsGrid(product: product),
        const SizedBox(height: 28),
        ProductReviewsSection(product: product),
        const SizedBox(height: 36),
      ],
    );

    if (isDesktop) {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 48),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: gallery),
                const SizedBox(width: 36),
                Expanded(flex: 5, child: details),
              ],
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          gallery,
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: details,
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopPurchaseRow(
    BuildContext context,
    ProductModel product,
    ProductVariantModel? selectedVariant,
  ) {
    final canAdd = selectedVariant != null && selectedVariant.isPurchasable;

    return AppButton(
      label: canAdd ? 'Add to Bag' : 'Out of Stock',
      icon: Icons.shopping_bag_outlined,
      variant: AppButtonVariant.filled,
      height: 50,
      radius: AppRadius.xs,
      isLoading: _isAddingToBag,
      onPressed: !canAdd
          ? null
          : () => _handleAddToBag(context, product, selectedVariant),
    );
  }

  Widget _buildBottomActionBar(BuildContext context, ProductModel product) {
    final selectedVariant = product.variants
        .where((v) => v.id == _selectedVariantId)
        .firstOrNull;
    final canAdd = selectedVariant != null && selectedVariant.isPurchasable;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primaryCanvas,
        border: Border(
          top: BorderSide(color: AppColors.hairlineDivider, width: 1.0),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TOTAL',
                    style: AppType.label(
                      size: 10.5,
                      tracking: 1.0,
                      color: AppColors.secondaryMutedText,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _effectivePriceText(product, selectedVariant),
                    style: AppType.body(17, weight: FontWeight.w700, color: AppColors.deepLuxuryAccent),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: AppButton(
                  label: canAdd ? 'Add to Bag' : 'Out of Stock',
                  height: 48,
                  isLoading: _isAddingToBag,
                  onPressed: !canAdd || _isAddingToBag
                      ? null
                      : () =>
                          _handleAddToBag(context, product, selectedVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductImageGallery extends StatelessWidget {
  const _ProductImageGallery({
    required this.productId,
    required this.images,
    required this.pageController,
    required this.activeIndex,
    required this.showTopScrim,
    required this.aspectRatio,
    required this.onPageChanged,
    required this.onThumbnailTap,
  });

  final String productId;
  final List<String?> images;
  final PageController pageController;
  final int activeIndex;
  final bool showTopScrim;
  final double aspectRatio;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onThumbnailTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: aspectRatio,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(
                showTopScrim ? 0 : AppRadius.xs,
              ),
              border: showTopScrim
                  ? const Border(
                      bottom: BorderSide(color: AppColors.hairlineDivider),
                    )
                  : Border.all(color: AppColors.hairlineDivider),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  controller: pageController,
                  itemCount: images.length,
                  onPageChanged: onPageChanged,
                  itemBuilder: (context, index) {
                    return Hero(
                      tag: index == 0
                          ? 'product-image-$productId'
                          : 'product-image-$productId-$index',
                      child: AppNetworkImage(
                        rawUrl: images[index],
                        fit: BoxFit.cover,
                        placeholder: Container(
                          color: AppColors.secondarySurface,
                          child: const Center(
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              size: 40,
                              color: AppColors.secondaryMutedText,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (showTopScrim)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 92,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.34),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                if (images.length > 1)
                  Positioned(
                    bottom: 14,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color:
                              AppColors.primaryCanvas.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: AppColors.controlBorder,
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(images.length, (idx) {
                            final isActive = idx == activeIndex;
                            return AnimatedContainer(
                              duration: AppMotion.fast,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: isActive ? 18 : 6,
                              height: 4,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? AppColors.deepLuxuryAccent
                                    : AppColors.controlBorder,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.pill),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 68,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: showTopScrim ? 20 : 0),
              itemCount: images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final isActive = index == activeIndex;
                return Pressable(
                  semanticLabel: 'View product image ${index + 1}',
                  focusRadius: AppRadius.xs,
                  onTap: () => onThumbnailTap(index),
                  child: Container(
                    width: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                      border: Border.all(
                        color: isActive
                            ? AppColors.deepLuxuryAccent
                            : AppColors.hairlineDivider,
                        width: isActive ? 1.8 : 0.9,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: AppNetworkImage(
                      rawUrl: images[index],
                      fit: BoxFit.cover,
                      placeholder: const ColoredBox(
                        color: AppColors.secondarySurface,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _SpecsGrid extends StatelessWidget {
  const _SpecsGrid({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final specs = <MapEntry<String, String>>[
      MapEntry(
        'Category',
        formatCatalogEnumLabel(product.wardrobeCategory),
      ),
      if (product.subcategory != null)
        MapEntry(
          'Subcategory',
          formatCatalogEnumLabel(product.subcategory!),
        ),
      MapEntry(
        'Primary Color',
        formatCatalogEnumLabel(product.primaryColor),
      ),
      if (product.material != null) MapEntry('Material', product.material!),
      if (product.style != null)
        MapEntry('Style', formatCatalogEnumLabel(product.style!)),
      if (product.seasons.isNotEmpty)
        MapEntry(
          'Seasons',
          product.seasons.map(formatCatalogEnumLabel).join(', '),
        ),
      if (product.occasions.isNotEmpty)
        MapEntry(
          'Occasions',
          product.occasions.map(formatCatalogEnumLabel).join(', '),
        ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider, width: 0.9),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        children: specs.map((entry) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.key,
                  style: AppType.body(13, weight: FontWeight.w500, color: AppColors.secondaryMutedText),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    entry.value,
                    textAlign: TextAlign.right,
                    style: AppType.body(13, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
                  ),
                ),
              ],
            ),
          );
        }).toList(growable: false),
      ),
    );
  }
}
