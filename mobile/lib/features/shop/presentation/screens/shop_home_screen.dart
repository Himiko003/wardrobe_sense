import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../design/design.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../providers/shop_providers.dart';
import '../widgets/catalog_filter_sheet.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/product_card.dart';

class ShopHomeScreen extends ConsumerStatefulWidget {
  const ShopHomeScreen({super.key});

  @override
  ConsumerState<ShopHomeScreen> createState() => _ShopHomeScreenState();
}

class _ShopHomeScreenState extends ConsumerState<ShopHomeScreen> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;

  bool _hasSearchText = false;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController();
    _scrollController = ScrollController();

    _searchController.addListener(_handleSearchControllerChanged);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_handleSearchControllerChanged)
      ..dispose();

    _scrollController.dispose();

    super.dispose();
  }

  void _handleSearchControllerChanged() {
    final next = _searchController.text.trim().isNotEmpty;

    if (next == _hasSearchText || !mounted) {
      return;
    }

    setState(() {
      _hasSearchText = next;
    });
  }

  void _clearSearch() {
    _searchController.clear();

    ref.read(productFilterProvider.notifier).setSearch('');
  }

  Future<void> _refresh() async {
    ref.invalidate(recommendedProductsProvider);
    ref.invalidate(catalogProductsProvider);
    ref.invalidate(categoriesProvider);

    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ProductFilterState>(productFilterProvider, (previous, next) {
      if ((next.search == null || next.search!.isEmpty) &&
          _searchController.text.isNotEmpty) {
        _searchController.clear();
      }
    });

    final recommendedAsync = ref.watch(recommendedProductsProvider);
    final catalogAsync = ref.watch(catalogProductsProvider);
    final wishlistAsync = ref.watch(wishlistNotifierProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    final wishlistCount = wishlistAsync.maybeWhen(
      data: (items) => items.length,
      orElse: () => 0,
    );

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      body: Stack(
        children: [
          const Positioned.fill(child: _CommerceAmbientLayer()),

          RefreshIndicator(
            color: AppColors.deepLuxuryAccent,
            backgroundColor: AppColors.primaryCanvas,
            onRefresh: _refresh,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                // Pinned Sticky Editorial Masthead (frosted Warm Ivory & Sage)
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _StickyShopMastheadDelegate(
                    topPadding: MediaQuery.paddingOf(context).top,
                    wishlistCount: wishlistCount,
                    cartCount: cartCount,
                    onFilter: () {
                      CatalogFilterSheet.show(context);
                    },
                    onWishlist: () {
                      context.push('/shop/wishlist');
                    },
                    onCart: () {
                      context.push('/cart');
                    },
                  ),
                ),

                // Editorial Title, Haute Marquee & Search
                SliverToBoxAdapter(
                  child: _CommerceEditorialHeader(
                    searchController: _searchController,
                    hasSearchText: _hasSearchText,
                    onSearchSubmitted: (value) {
                      ref
                          .read(productFilterProvider.notifier)
                          .setSearch(value.trim());
                    },
                    onClearSearch: _clearSearch,
                  ),
                ),

                // AI Wardrobe Gap Callout Banner (Soft Sage Editorial Card)
                const SliverToBoxAdapter(
                  child: _WardrobeGapBanner(),
                ),

                // Curated For Your Wardrobe Lookbook Rail
                if (recommendedAsync.maybeWhen(
                  data: (items) => items.isNotEmpty,
                  orElse: () => false,
                ))
                  SliverToBoxAdapter(
                    child: _RecommendedRail(asyncValue: recommendedAsync),
                  ),

                // Category Filter Bar & Options
                SliverToBoxAdapter(
                  child: _ShopFilterHeader(
                    onFilter: () {
                      CatalogFilterSheet.show(context);
                    },
                  ),
                ),

                // Catalog Section Header
                SliverToBoxAdapter(
                  child: _CatalogSectionHeader(asyncValue: catalogAsync),
                ),

                // Editorial 2-Column Catalog Grid
                catalogAsync.when(
                  loading: () {
                    return const SliverPadding(
                      padding: EdgeInsets.fromLTRB(20, 8, 20, 40),
                      sliver: _CatalogLoadingGrid(),
                    );
                  },
                  error: (error, stackTrace) {
                    return SliverToBoxAdapter(
                      child: _CatalogErrorState(
                        onRetry: () {
                          ref.invalidate(catalogProductsProvider);
                        },
                      ),
                    );
                  },
                  data: (response) {
                    final items = response.items;

                    if (items.isEmpty) {
                      return const SliverToBoxAdapter(
                        child: _CatalogEmptyState(),
                      );
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 28,
                          childAspectRatio: 0.58,
                        ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final product = items[index];

                          return _ProductReveal(
                            index: index,
                            child: _CommerceProductCard(
                              product: product,
                              onTap: () {
                                context.push('/shop/product/${product.id}');
                              },
                            ),
                          );
                        }, childCount: items.length),
                      ),
                    );
                  },
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 126)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ──────────────────────────────────────────────
 * STICKY MASTHEAD (PINNED & FROSTED WARM IVORY)
 * ────────────────────────────────────────────── */

class _StickyShopMastheadDelegate extends SliverPersistentHeaderDelegate {
  const _StickyShopMastheadDelegate({
    required this.topPadding,
    required this.wishlistCount,
    required this.cartCount,
    required this.onFilter,
    required this.onWishlist,
    required this.onCart,
  });

  final double topPadding;
  final int wishlistCount;
  final int cartCount;

  final VoidCallback onFilter;
  final VoidCallback onWishlist;
  final VoidCallback onCart;

  @override
  double get minExtent => topPadding + 52.0;

  @override
  double get maxExtent => topPadding + 52.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final isScrolled = overlapsContent || shrinkOffset > 0;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: isScrolled ? 16.0 : 0.001,
          sigmaY: isScrolled ? 16.0 : 0.001,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: isScrolled
                ? AppColors.primaryCanvas.withValues(alpha: 0.94)
                : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: isScrolled
                    ? AppColors.hairlineDivider
                    : Colors.transparent,
                width: 1.0,
              ),
            ),
          ),
          padding: EdgeInsets.only(top: topPadding),
          alignment: Alignment.center,
          child: SizedBox(
            height: 52,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'WARDROBE SENSE',
                            style: GoogleFonts.dmMono(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.2,
                              color: AppColors.primaryTypographyInk,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.sageSurfaceTint,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: AppColors.hairlineDivider,
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              'VOL. 04',
                              style: GoogleFonts.dmMono(
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                                color: AppColors.deepLuxuryAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CommerceIconButton(
                        icon: Icons.tune_outlined,
                        tooltip: context.l10n.filterAndSortTooltip,
                        onPressed: onFilter,
                      ),
                      const SizedBox(width: 8),
                      _CommerceIconButton(
                        icon: Icons.favorite_border_rounded,
                        tooltip: context.l10n.wishlistTooltip,
                        badge: wishlistCount > 0 ? wishlistCount : null,
                        onPressed: onWishlist,
                      ),
                      const SizedBox(width: 8),
                      _CommerceIconButton(
                        icon: Icons.shopping_bag_outlined,
                        tooltip: context.l10n.shoppingBag,
                        badge: cartCount > 0 ? cartCount : null,
                        onPressed: onCart,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyShopMastheadDelegate oldDelegate) {
    return oldDelegate.topPadding != topPadding ||
        oldDelegate.wishlistCount != wishlistCount ||
        oldDelegate.cartCount != cartCount;
  }
}

/* ──────────────────────────────────────────────
 * EDITORIAL HEADER
 * ────────────────────────────────────────────── */

class _CommerceEditorialHeader extends StatelessWidget {
  const _CommerceEditorialHeader({
    required this.searchController,
    required this.hasSearchText,
    required this.onSearchSubmitted,
    required this.onClearSearch,
  });

  final TextEditingController searchController;
  final bool hasSearchText;

  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.curatedCommerceTitle,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 32,
              fontWeight: FontWeight.w600,
              height: 1.08,
              letterSpacing: -0.5,
              color: AppColors.primaryTypographyInk,
            ),
          ),

          const SizedBox(height: 10),

          // Haute-Couture Marquee Ribbon
          Container(
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: const BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(
                  color: AppColors.hairlineDivider,
                  width: 1.0,
                ),
              ),
            ),
            child: Marquee(
              text:
                  '✦  ARCHITECTURAL CUTS  ✦  FRENCH FLAX LINEN  ✦  SCULPTURAL KNITS  ✦  INTENTIONAL SILHOUETTES  ✦  TACTILE LUXURY  ✦  ',
              style: GoogleFonts.dmMono(
                fontSize: 9.0,
                color: AppColors.secondaryMutedText,
                letterSpacing: 2.0,
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Minimalist Boutique Search Input
          Container(
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: AppColors.hairlineDivider,
                width: 1.0,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: TextField(
              controller: searchController,
              onSubmitted: onSearchSubmitted,
              textInputAction: TextInputAction.search,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                color: AppColors.primaryTypographyInk,
              ),
              decoration: InputDecoration(
                hintText: context.l10n.searchCatalogHint,
                hintStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: AppColors.secondaryMutedText,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.secondaryMutedText,
                  size: 20,
                ),
                suffixIcon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: hasSearchText
                      ? IconButton(
                          key: const ValueKey('clear'),
                          tooltip: context.l10n.clearSearch,
                          onPressed: onClearSearch,
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.secondaryMutedText,
                          ),
                        )
                      : const SizedBox(key: ValueKey('empty'), width: 12),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ──────────────────────────────────────────────
 * WARDROBE GAP BANNER (AI PERSPECTIVE)
 * ────────────────────────────────────────────── */

class _WardrobeGapBanner extends StatelessWidget {
  const _WardrobeGapBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.sageSurfaceTint,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: AppColors.hairlineDivider,
            width: 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryBrandAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'AI WARDROBE GAP ANALYSIS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmMono(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppColors.deepLuxuryAccent,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'CURATED EDIT',
                  style: GoogleFonts.dmMono(
                    fontSize: 8.0,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                    color: AppColors.secondaryMutedText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Wardrobe Perspective: Elevating Your Smart-Casual Rotation',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.deepLuxuryAccent,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Our stylist engine identified an opportunity to bridge your tailored pieces with everyday rotation using curated tonal layers.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                color: AppColors.primaryTypographyInk.withValues(alpha: 0.8),
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommerceIconButton extends StatefulWidget {
  const _CommerceIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final int? badge;

  @override
  State<_CommerceIconButton> createState() => _CommerceIconButtonState();
}

class _CommerceIconButtonState extends State<_CommerceIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: GestureDetector(
        onTapDown: (_) {
          setState(() => _pressed = true);
          HapticFeedback.lightImpact();
        },
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onPressed();
        },
        child: AnimatedScale(
          scale: _pressed ? 0.92 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: AppColors.hairlineDivider,
                width: 1.0,
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: Icon(
                    widget.icon,
                    color: AppColors.deepLuxuryAccent,
                    size: 19,
                  ),
                ),
                if (widget.badge != null)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: _CountBadge(value: widget.badge!),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.deepLuxuryAccent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.primaryCanvas, width: 1.2),
      ),
      alignment: Alignment.center,
      child: Text(
        value > 99 ? '99+' : '$value',
        style: GoogleFonts.dmMono(
          fontSize: 7.5,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryCanvas,
        ),
      ),
    );
  }
}

/* ──────────────────────────────────────────────
 * RECOMMENDED RAIL
 * ────────────────────────────────────────────── */

class _RecommendedRail extends StatefulWidget {
  const _RecommendedRail({required this.asyncValue});

  final AsyncValue<dynamic> asyncValue;

  @override
  State<_RecommendedRail> createState() => _RecommendedRailState();
}

class _RecommendedRailState extends State<_RecommendedRail> {
  late final ScrollController _scrollController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    const itemStride = 210.0 + 14.0;
    final page = (_scrollController.offset / itemStride).round();
    if (page != _currentPage) {
      setState(() {
        _currentPage = page;
      });
      HapticFeedback.selectionClick();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.asyncValue.when(
      loading: () =>
          const SizedBox(height: 360, child: _RecommendedLoadingRail()),
      error: (_, _) => const SizedBox.shrink(),
      data: (recommended) {
        if (recommended.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Container(
                      height: 24,
                      width: 24,
                      decoration: BoxDecoration(
                        color: AppColors.sageSurfaceTint,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: AppColors.hairlineDivider,
                          width: 1.0,
                        ),
                      ),
                      child: const Icon(
                        Icons.diamond_outlined,
                        size: 13,
                        color: AppColors.deepLuxuryAccent,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.l10n.curatedForYourWardrobe,
                        style: GoogleFonts.dmMono(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: AppColors.primaryTypographyInk,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondarySurface,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: AppColors.hairlineDivider,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        '${recommended.length} CURATED',
                        style: GoogleFonts.dmMono(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: AppColors.deepLuxuryAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 265,
                child: ListView.separated(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: recommended.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final product = recommended[index];

                    return SizedBox(
                      width: 200,
                      child: _CommerceProductCard(
                        product: product,
                        onTap: () {
                          context.push('/shop/product/${product.id}');
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    recommended.length.clamp(0, 7),
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 3,
                      width: i == _currentPage ? 18 : 5,
                      decoration: BoxDecoration(
                        color: i == _currentPage
                            ? AppColors.deepLuxuryAccent
                            : AppColors.hairlineDivider,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RecommendedLoadingRail extends StatelessWidget {
  const _RecommendedLoadingRail();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SkeletonLine(width: 170, height: 14),
          const SizedBox(height: 10),
          const _SkeletonLine(width: 250, height: 11),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              children: const [
                Expanded(child: _ProductSkeleton()),
                SizedBox(width: 12),
                Expanded(child: _ProductSkeleton()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ──────────────────────────────────────────────
 * FILTER HEADER
 * ────────────────────────────────────────────── */

class _ShopFilterHeader extends StatelessWidget {
  const _ShopFilterHeader({required this.onFilter});

  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
      child: Row(
        children: [
          const Expanded(child: SizedBox(height: 42, child: CategoryChipBar())),
          const SizedBox(width: 8),
          _CompactFilterButton(onPressed: onFilter),
        ],
      ),
    );
  }
}

class _CompactFilterButton extends StatelessWidget {
  const _CompactFilterButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
      scale: 0.92,
      child: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: AppColors.secondarySurface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: AppColors.hairlineDivider,
            width: 1.0,
          ),
        ),
        child: const Icon(
          Icons.filter_list_rounded,
          color: AppColors.deepLuxuryAccent,
          size: 18,
        ),
      ),
    );
  }
}

/* ──────────────────────────────────────────────
 * CATALOG HEADER
 * ────────────────────────────────────────────── */

class _CatalogSectionHeader extends StatelessWidget {
  const _CatalogSectionHeader({required this.asyncValue});

  final AsyncValue<dynamic> asyncValue;

  @override
  Widget build(BuildContext context) {
    final itemCount = asyncValue.maybeWhen(
      data: (response) => response.items.length,
      orElse: () => 0,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              context.l10n.collectionTitle,
              style: GoogleFonts.dmMono(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.8,
                color: AppColors.primaryTypographyInk,
              ),
            ),
          ),
          if (itemCount > 0)
            Text(
              '$itemCount PIECES',
              style: GoogleFonts.dmMono(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppColors.secondaryMutedText,
              ),
            ),
        ],
      ),
    );
  }
}

/* ──────────────────────────────────────────────
 * PRODUCT CARD MOTION
 * ────────────────────────────────────────────── */

class _CommerceProductCard extends StatefulWidget {
  const _CommerceProductCard({required this.product, required this.onTap});

  final dynamic product;
  final VoidCallback onTap;

  @override
  State<_CommerceProductCard> createState() => _CommerceProductCardState();
}

class _CommerceProductCardState extends State<_CommerceProductCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        HapticFeedback.lightImpact();
      },
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 140),
        child: ProductCard(product: widget.product, onTap: null),
      ),
    );
  }
}

/* ──────────────────────────────────────────────
 * REVEAL MOTION
 * ────────────────────────────────────────────── */

class _ProductReveal extends StatefulWidget {
  const _ProductReveal({
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  State<_ProductReveal> createState() => _ProductRevealState();
}

class _ProductRevealState extends State<_ProductReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
      child: widget.child,
      builder: (context, child) {
        final value = _controller.value;

        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }
}

/* ──────────────────────────────────────────────
 * LOADING SKELETON
 * ────────────────────────────────────────────── */

class _CatalogLoadingGrid extends SliverGrid {
  const _CatalogLoadingGrid()
      : super(
          delegate: const SliverChildBuilderDelegate(_builder, childCount: 6),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 28,
            childAspectRatio: 0.58,
          ),
        );

  static Widget _builder(BuildContext context, int index) {
    return const _ProductSkeleton();
  }
}

class _ProductSkeleton extends StatelessWidget {
  const _ProductSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Expanded(
          child: _SkeletonBlock(radius: 4),
        ),
        SizedBox(height: 10),
        _SkeletonLine(width: 80, height: 10),
        SizedBox(height: 5),
        _SkeletonLine(width: 130, height: 12),
        SizedBox(height: 5),
        _SkeletonLine(width: 70, height: 12),
      ],
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: AppColors.hairlineDivider,
          width: 1.0,
        ),
      ),
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

/* ──────────────────────────────────────────────
 * EMPTY / ERROR
 * ────────────────────────────────────────────── */

class _CatalogEmptyState extends StatelessWidget {
  const _CatalogEmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 48, 28, 56),
      child: Column(
        children: [
          Container(
            height: 72,
            width: 72,
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.hairlineDivider),
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 32,
              color: AppColors.secondaryMutedText,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No matching pieces',
            textAlign: TextAlign.center,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryTypographyInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try a different search or loosen your filters.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.secondaryMutedText,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _CatalogErrorState extends StatelessWidget {
  const _CatalogErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 50, 24, 50),
      child: Column(
        children: [
          Container(
            height: 72,
            width: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.secondarySurface,
              border: Border.all(color: AppColors.hairlineDivider),
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              size: 30,
              color: AppColors.secondaryMutedText,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Unable to load the collection',
            textAlign: TextAlign.center,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryTypographyInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Something interrupted the catalog request.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.secondaryMutedText,
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Try Again',
            variant: AppButtonVariant.outline,
            expand: false,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

/* ──────────────────────────────────────────────
 * AMBIENT LAYER
 * ────────────────────────────────────────────── */

class _CommerceAmbientLayer extends StatelessWidget {
  const _CommerceAmbientLayer();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _CommerceAmbientPainter());
  }
}

class _CommerceAmbientPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Upper-right subtle mist sage atmospheric radiance
    final sagePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.85, -0.85),
        radius: 1.1,
        colors: [
          AppColors.sageSurfaceTint.withValues(alpha: 0.6),
          AppColors.sageSurfaceTint.withValues(alpha: 0.15),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sagePaint);

    // Center-left subtle oatmeal warmth
    final stonePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.85, 0.35),
        radius: 0.9,
        colors: [
          AppColors.secondarySurface.withValues(alpha: 0.5),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, stonePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
