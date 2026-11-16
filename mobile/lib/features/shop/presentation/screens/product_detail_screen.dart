import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../data/models/product_compatibility_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/product_variant_model.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../providers/shop_providers.dart';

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

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.idOrSlug));

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primaryCanvas.withValues(alpha: 0.92),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.hairlineDivider, width: 0.8),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: AppColors.deepLuxuryAccent,
                size: 19,
              ),
              tooltip: context.l10n.backButton,
              onPressed: () => context.pop(),
            ),
          ),
        ),
        title: productAsync.maybeWhen(
          data: (p) => Text(
            p.brand?.name.toUpperCase() ?? 'WARDROBE SENSE',
            style: GoogleFonts.dmMono(
              fontSize: 10.5,
              letterSpacing: 1.8,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryTypographyInk,
            ),
          ),
          orElse: () => const SizedBox.shrink(),
        ),
        actions: [
          productAsync.maybeWhen(
            data: (product) {
              final isWishlisted =
                  ref.watch(wishlistNotifierProvider).maybeWhen(
                        data: (items) =>
                            items.any((i) => i.productId == product.id),
                        orElse: () => product.isWishlisted,
                      );

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primaryCanvas.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.hairlineDivider,
                      width: 0.8,
                    ),
                  ),
                  child: IconButton(
                    icon: Icon(
                      isWishlisted
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isWishlisted
                          ? AppColors.primaryBrandAccent
                          : AppColors.deepLuxuryAccent,
                      size: 19,
                    ),
                    tooltip: context.l10n.wishlistTooltip,
                    onPressed: () {
                      ref
                          .read(wishlistNotifierProvider.notifier)
                          .toggleWishlist(product);
                    },
                  ),
                ),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: productAsync.when(
        data: (product) => _buildProductContent(context, product),
        loading: () => const Center(
          child: LoadingState(message: 'Fetching piece details...'),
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
      bottomNavigationBar: productAsync.maybeWhen(
        data: (product) => _buildBottomActionBar(context, product),
        orElse: () => null,
      ),
    );
  }

  Widget _buildProductContent(BuildContext context, ProductModel product) {
    if (_selectedVariantId == null && product.variants.isNotEmpty) {
      final firstAvailable = product.variants.firstWhere(
        (v) => v.isAvailable && v.inventoryQuantity > 0,
        orElse: () => product.variants.first,
      );
      _selectedVariantId = firstAvailable.id;
    }

    final images = product.images.isNotEmpty
        ? product.images
            .map((img) => resolveImageUrl(img.imageUrl) ?? img.imageUrl)
            .toList()
        : [product.primaryImageUrl];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Dominant Editorial Image Gallery (3:4 Ratio Framing)
          Stack(
            children: [
              Container(
                height: 480,
                width: double.infinity,
                color: AppColors.secondarySurface,
                child: PageView.builder(
                  controller: _imagePageController,
                  itemCount: images.length,
                  onPageChanged: (index) {
                    setState(() => _activeImageIndex = index);
                  },
                  itemBuilder: (context, index) {
                    return Hero(
                      tag: index == 0
                          ? 'product-image-${product.id}'
                          : 'product-image-${product.id}-$index',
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
              ),

              // Bottom Hairline border
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 1,
                  color: AppColors.hairlineDivider,
                ),
              ),

              // Page Indicator
              if (images.length > 1)
                Positioned(
                  bottom: 16,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(images.length, (idx) {
                      final isActive = idx == _activeImageIndex;
                      return AnimatedContainer(
                        duration: AppMotion.fast,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: isActive ? 20 : 5,
                        height: 3,
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.deepLuxuryAccent
                              : AppColors.hairlineDivider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 2. Brand in Tracked-Out Uppercase Muted Sage
                if (product.brand != null)
                  Text(
                    product.brand!.name.toUpperCase(),
                    style: GoogleFonts.dmMono(
                      fontSize: 10.5,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                const SizedBox(height: 6),

                // 3. Product Title in large Cormorant Garamond Serif
                Text(
                  product.name,
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    height: 1.1,
                    letterSpacing: -0.5,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
                const SizedBox(height: 12),

                // 4. Price in Clean Plus Jakarta Sans
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            product.formattedPrice,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepLuxuryAccent,
                            ),
                          ),
                          if (product.formattedCompareAtPrice != null)
                            Text(
                              product.formattedCompareAtPrice!,
                              style: GoogleFonts.dmMono(
                                fontSize: 13,
                                color: AppColors.secondaryMutedText,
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
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondarySurface,
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(
                            color: AppColors.hairlineDivider,
                            width: 0.8,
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
                              style: GoogleFonts.dmMono(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepLuxuryAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),

                // 5. Variant / Size Selector
                if (product.variants.isNotEmpty) ...[
                  Text(
                    'SELECT SIZE',
                    style: GoogleFonts.dmMono(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: product.variants.map((v) {
                      final isSelected = v.id == _selectedVariantId;
                      final isOutOfStock =
                          !v.isAvailable || v.inventoryQuantity <= 0;

                      return AppChip(
                        label: v.size,
                        selected: isSelected,
                        onTap: isOutOfStock
                            ? null
                            : () {
                                setState(() => _selectedVariantId = v.id);
                              },
                      );
                    }).toList(),
                  ),
                  _buildStockHint(product),
                  const SizedBox(height: 28),
                ],

                // 6. "Why Wardrobe Sense Recommends This" in Soft Sage Container
                _buildWardrobeCompatibilitySection(context, product),
                const SizedBox(height: 28),

                // 7. Product Description & Specifications
                Text(
                  'ABOUT THIS PIECE',
                  style: GoogleFonts.dmMono(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: AppColors.secondaryMutedText,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  product.description,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    height: 1.6,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
                const SizedBox(height: 18),

                _buildSpecsGrid(context, product),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockHint(ProductModel product) {
    if (_selectedVariantId == null) return const SizedBox.shrink();

    final selectedVariant = product.variants.firstWhere(
      (v) => v.id == _selectedVariantId,
      orElse: () => product.variants.first,
    );

    if (selectedVariant.inventoryQuantity <= 3 &&
        selectedVariant.inventoryQuantity > 0) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          children: [
            const Icon(
              Icons.bolt_rounded,
              size: 14,
              color: AppColors.deepLuxuryAccent,
            ),
            const SizedBox(width: 4),
            Text(
              'Only ${selectedVariant.inventoryQuantity} left in stock — curated atelier reserve',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.deepLuxuryAccent,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildWardrobeCompatibilitySection(
    BuildContext context,
    ProductModel product,
  ) {
    final compatAsync = ref.watch(productCompatibilityProvider(product.id));

    return compatAsync.when(
      data: (compat) => _buildCompatibilityCard(context, product, compat),
      loading: () => Container(
        decoration: BoxDecoration(
          color: AppColors.sageSurfaceTint,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.hairlineDivider, width: 1.0),
        ),
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.deepLuxuryAccent,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Analyzing compatibility with your wardrobe...',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.deepLuxuryAccent,
                ),
              ),
            ],
          ),
        ),
      ),
      error: (_, _) => const SizedBox.shrink(),
    );
  }

  Widget _buildCompatibilityCard(
    BuildContext context,
    ProductModel product,
    ProductCompatibilityModel compat,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.sageSurfaceTint,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.hairlineDivider, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Lead
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'WHY WARDROBE SENSE RECOMMENDS THIS',
                  style: GoogleFonts.dmMono(
                    fontSize: 9.0,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryCanvas,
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
                      '${compat.overallScore}% MATCH',
                      style: GoogleFonts.dmMono(
                        fontSize: 9.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepLuxuryAccent,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Header Title
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 15,
                color: AppColors.deepLuxuryAccent,
              ),
              const SizedBox(width: 6),
              Text(
                'WARDROBE COMPATIBILITY',
                style: GoogleFonts.dmMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppColors.deepLuxuryAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Natural Language Rationale as an editorial pull-quote
          Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: AppColors.primaryBrandAccent,
                  width: 2.0,
                ),
              ),
            ),
            child: Text(
              compat.explanation,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 16,
                height: 1.35,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryTypographyInk,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Wardrobe Gap Recommendation Pill
          if (compat.gapRecommendation != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primaryCanvas,
                borderRadius: BorderRadius.circular(3),
                border: Border.all(
                  color: AppColors.hairlineDivider,
                  width: 0.8,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 15,
                    color: AppColors.deepLuxuryAccent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Fills Gap: ${compat.gapRecommendation!}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.deepLuxuryAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // 3 Metric Breakdown Bars
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Color Harmony',
                  score: compat.colorScore,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Style Fit',
                  score: compat.styleScore,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Occasion',
                  score: compat.occasionScore,
                ),
              ),
            ],
          ),

          // Pairs With Your Owned Items Horizontal Rail
          if (compat.pairedItems.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'PAIRS SEAMLESSLY WITH YOUR CLOSET',
              style: GoogleFonts.dmMono(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppColors.deepLuxuryAccent,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Pairs well with your existing wardrobe',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: AppColors.secondaryMutedText,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: compat.pairedItems.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final owned = compat.pairedItems[index];
                  return Pressable(
                    onTap: () => context.push('/wardrobe/${owned.id}'),
                    child: Container(
                      width: 95,
                      decoration: BoxDecoration(
                        color: AppColors.primaryCanvas,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: AppColors.hairlineDivider,
                          width: 0.8,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: SizedBox(
                              width: double.infinity,
                              child: AppNetworkImage(
                                rawUrl: owned.imageUrl,
                                fit: BoxFit.cover,
                                placeholder: Container(
                                  color: AppColors.secondarySurface,
                                  child: const Center(
                                    child: Icon(
                                      Icons.checkroom_outlined,
                                      size: 22,
                                      color: AppColors.secondaryMutedText,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 5,
                            ),
                            child: Text(
                              owned.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryTypographyInk,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required int score,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.hairlineDivider, width: 0.8),
      ),
      child: Column(
        children: [
          Text(
            '$score%',
            style: GoogleFonts.dmMono(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.deepLuxuryAccent,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
              color: AppColors.secondaryMutedText,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSpecsGrid(BuildContext context, ProductModel product) {
    final specs = <MapEntry<String, String>>[
      MapEntry('Category', product.wardrobeCategory),
      if (product.subcategory != null)
        MapEntry('Subcategory', product.subcategory!),
      MapEntry('Primary Color', product.primaryColor),
      if (product.material != null) MapEntry('Material', product.material!),
      if (product.style != null) MapEntry('Style Aesthetic', product.style!),
      if (product.seasons.isNotEmpty)
        MapEntry('Seasons', product.seasons.join(', ')),
      if (product.occasions.isNotEmpty)
        MapEntry('Occasions', product.occasions.join(', ')),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.hairlineDivider, width: 1.0),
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
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: AppColors.secondaryMutedText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    entry.value,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryTypographyInk,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBottomActionBar(BuildContext context, ProductModel product) {
    ProductVariantModel? selectedVariant;
    if (_selectedVariantId != null && product.variants.isNotEmpty) {
      selectedVariant = product.variants
          .where((v) => v.id == _selectedVariantId)
          .firstOrNull;
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primaryCanvas,
        border: Border(
          top: BorderSide(
            color: AppColors.hairlineDivider,
            width: 1.0,
          ),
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
                    style: GoogleFonts.dmMono(
                      fontSize: 9.0,
                      letterSpacing: 1.2,
                      color: AppColors.secondaryMutedText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.formattedPrice,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepLuxuryAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepLuxuryAccent,
                      foregroundColor: AppColors.primaryCanvas,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    onPressed: () async {
                      HapticFeedback.mediumImpact();
                      final variant =
                          selectedVariant ?? product.variants.firstOrNull;
                      if (variant == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please select an available size.'),
                            backgroundColor: AppColors.deepLuxuryAccent,
                          ),
                        );
                        return;
                      }

                      try {
                        await ref.read(cartNotifierProvider.notifier).addItem(
                              productId: product.id,
                              variantId: variant.id,
                              quantity: 1,
                            );

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Added "${product.name}" (Size ${variant.size}) to bag.',
                                style: GoogleFonts.plusJakartaSans(
                                  color: AppColors.primaryCanvas,
                                ),
                              ),
                              backgroundColor: AppColors.deepLuxuryAccent,
                              action: SnackBarAction(
                                label: 'VIEW BAG',
                                textColor: AppColors.primaryBrandAccent,
                                onPressed: () => context.push('/cart'),
                              ),
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to add to bag: $e'),
                              backgroundColor: AppColors.deepLuxuryAccent,
                            ),
                          );
                        }
                      }
                    },
                    child: Text(
                      'Add to Bag',
                      style: GoogleFonts.dmMono(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: AppColors.primaryCanvas,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
