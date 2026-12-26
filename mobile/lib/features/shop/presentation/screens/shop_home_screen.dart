import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../design/design.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../data/models/product_model.dart';
import '../providers/shop_providers.dart';
import '../widgets/catalog_filter_sheet.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/guest_auth_prompt.dart';
import '../widgets/product_card.dart';

class ShopHomeScreen extends ConsumerStatefulWidget {
  const ShopHomeScreen({super.key});

  @override
  ConsumerState<ShopHomeScreen> createState() => _ShopHomeScreenState();
}

class _ShopHomeScreenState extends ConsumerState<ShopHomeScreen> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;
  final GlobalKey _collectionSectionKey = GlobalKey();

  bool _hasSearchText = false;
  Timer? _searchDebounce;
  final List<ProductModel> _extraPagesItems = <ProductModel>[];
  int _loadedPage = 1;
  bool _isLoadingMore = false;
  String? _loadMoreError;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController();
    _scrollController = ScrollController();

    _searchController.addListener(_handleSearchControllerChanged);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController
      ..removeListener(_handleSearchControllerChanged)
      ..dispose();

    _scrollController.dispose();

    super.dispose();
  }

  void _handleSearchControllerChanged() {
    final text = _searchController.text;
    final next = text.trim().isNotEmpty;

    if (next != _hasSearchText && mounted) {
      setState(() {
        _hasSearchText = next;
      });
    }

    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      ref.read(productFilterProvider.notifier).setSearch(text.trim());
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    ref.read(productFilterProvider.notifier).setSearch('');
  }

  Future<void> _loadNextPage(int totalPages) async {
    if (_isLoadingMore || _loadedPage >= totalPages) return;

    final nextPage = _loadedPage + 1;
    final filter = ref.read(productFilterProvider);
    setState(() {
      _isLoadingMore = true;
      _loadMoreError = null;
    });

    try {
      final repo = ref.read(catalogRepositoryProvider);
      final response = await repo.getProducts(
        category: filter.category,
        brand: filter.brand,
        style: filter.style,
        minPrice: filter.minPrice,
        maxPrice: filter.maxPrice,
        search: filter.search,
        sort: filter.sort,
        page: nextPage,
        limit: 20,
      );

      if (!mounted || ref.read(productFilterProvider) != filter) {
        return;
      }

      setState(() {
        _loadedPage = nextPage;
        _extraPagesItems.addAll(response.items);
        _isLoadingMore = false;
        _loadMoreError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingMore = false;
        _loadMoreError = 'Could not load more pieces.';
      });
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(recommendedProductsProvider);
    ref.invalidate(catalogProductsProvider);
    ref.invalidate(categoriesProvider);

    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  Widget _editorialWidth(Widget child) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ProductFilterState>(productFilterProvider, (previous, next) {
      if ((next.search == null || next.search!.isEmpty) &&
          _searchController.text.isNotEmpty) {
        _searchController.clear();
      }
      if (previous != next) {
        setState(() {
          _extraPagesItems.clear();
          _loadedPage = 1;
          _isLoadingMore = false;
          _loadMoreError = null;
        });
      }
    });

    final recommendedAsync = ref.watch(recommendedProductsProvider);
    final catalogAsync = ref.watch(catalogProductsProvider);
    final wishlistAsync = ref.watch(wishlistNotifierProvider);
    final cartCount = ref.watch(cartItemCountProvider);
    final isAuthenticated =
        ref.watch(authControllerProvider) is AuthStateAuthenticated;
    final currentFilter = ref.watch(productFilterProvider);
    final showHeroBanner = !_hasSearchText &&
        (currentFilter.category == null || currentFilter.category!.isEmpty) &&
        (currentFilter.brand == null || currentFilter.brand!.isEmpty) &&
        (currentFilter.style == null || currentFilter.style!.isEmpty) &&
        currentFilter.minPrice == null &&
        currentFilter.maxPrice == null;

    final wishlistCount = wishlistAsync.maybeWhen(
      data: (items) => items.length,
      orElse: () => 0,
    );

    final hasRecommended = recommendedAsync.maybeWhen(
      data: (items) => items.isNotEmpty,
      orElse: () => false,
    );

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = math.min(constraints.maxWidth, 1120.0);
          final crossAxisCount = availableWidth >= 900
              ? 4
              : availableWidth >= 560
                  ? 3
                  : 2;
          const horizontalPadding = 20.0;
          const crossAxisSpacing = 16.0;
          final gridWidth = availableWidth - (horizontalPadding * 2);
          final tileWidth =
              (gridWidth - (crossAxisSpacing * (crossAxisCount - 1))) /
                  crossAxisCount;
          final textScale = MediaQuery.textScalerOf(context).scale(1.0);
          final captionHeight = 86.0 * textScale.clamp(1.0, 1.45);
          final mainAxisExtent = tileWidth * (4 / 3) + captionHeight;

          return RefreshIndicator(
            color: AppColors.deepLuxuryAccent,
            backgroundColor: AppColors.primaryCanvas,
            onRefresh: _refresh,
            child: FocusTraversalGroup(
              policy: ReadingOrderTraversalPolicy(),
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _StickyShopMastheadDelegate(
                      topPadding: MediaQuery.paddingOf(context).top,
                      wishlistCount: wishlistCount,
                      cartCount: cartCount,
                      isAuthenticated: isAuthenticated,
                      onFilter: () => CatalogFilterSheet.show(context),
                      onWishlist: () {
                        if (!ensureAuthenticatedOrPromptLogin(
                          context,
                          ref,
                          message: 'Sign in to view your wishlist.',
                        )) {
                          return;
                        }
                        context.push('/shop/wishlist');
                      },
                      onCart: () {
                        if (!ensureAuthenticatedOrPromptLogin(
                          context,
                          ref,
                          message: 'Sign in to view your shopping bag.',
                        )) {
                          return;
                        }
                        context.push('/cart');
                      },
                      onAccount: () {
                        if (isAuthenticated) {
                          context.go('/profile');
                        } else {
                          context.push('/auth/login');
                        }
                      },
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _editorialWidth(
                      _CommerceEditorialHeader(
                        searchController: _searchController,
                        hasSearchText: _hasSearchText,
                        onSearchSubmitted: (value) {
                          _searchDebounce?.cancel();
                          ref
                              .read(productFilterProvider.notifier)
                              .setSearch(value.trim());
                        },
                        onClearSearch: _clearSearch,
                      ),
                    ),
                  ),
                  if (showHeroBanner)
                    SliverToBoxAdapter(
                      child: _editorialWidth(
                        _ShopEditorialHeroBanner(
                          onShopNow: () {
                            final ctx = _collectionSectionKey.currentContext;
                            if (ctx != null) {
                              Scrollable.ensureVisible(
                                ctx,
                                duration: const Duration(milliseconds: 420),
                                curve: Curves.easeOutCubic,
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  if (hasRecommended)
                    SliverToBoxAdapter(
                      child: _editorialWidth(
                        _RecommendedRail(asyncValue: recommendedAsync),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: _editorialWidth(
                      _ShopFilterHeader(
                        onFilter: () => CatalogFilterSheet.show(context),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    key: _collectionSectionKey,
                    child: _editorialWidth(
                      _CatalogSectionHeader(asyncValue: catalogAsync),
                    ),
                  ),
                  catalogAsync.when(
                    loading: () {
                      return SliverToBoxAdapter(
                        child: _editorialWidth(
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: crossAxisCount * 2,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: crossAxisSpacing,
                                mainAxisSpacing: 24,
                                mainAxisExtent: mainAxisExtent,
                              ),
                              itemBuilder: (_, _) => const _ProductSkeleton(),
                            ),
                          ),
                        ),
                      );
                    },
                    error: (error, stackTrace) {
                      return SliverToBoxAdapter(
                        child: _editorialWidth(
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: ErrorState(
                              title: 'Unable to load the collection',
                              message:
                                  'Something interrupted the catalog request.',
                              retryLabel: 'Try Again',
                              onRetry: () {
                                ref.invalidate(catalogProductsProvider);
                              },
                            ),
                          ),
                        ),
                      );
                    },
                    data: (response) {
                      final seenIds = <String>{};
                      final items = <ProductModel>[];
                      for (final p in [
                        ...response.items,
                        ..._extraPagesItems,
                      ]) {
                        if (seenIds.add(p.id)) {
                          items.add(p);
                        }
                      }

                      if (items.isEmpty) {
                        return SliverToBoxAdapter(
                          child: _editorialWidth(
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: EmptyState(
                                icon: Icons.search_off_rounded,
                                title: 'No matching pieces',
                                message:
                                    'Try a different search or loosen your filters.',
                              ),
                            ),
                          ),
                        );
                      }

                      final hasMorePages =
                          _loadedPage < response.pagination.totalPages;

                      return SliverToBoxAdapter(
                        child: _editorialWidth(
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                            child: Column(
                              children: [
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics:
                                      const NeverScrollableScrollPhysics(),
                                  itemCount: items.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: crossAxisSpacing,
                                    mainAxisSpacing: 26,
                                    mainAxisExtent: mainAxisExtent,
                                  ),
                                  itemBuilder: (context, index) {
                                    final product = items[index];
                                    return ProductCard(
                                      product: product,
                                      onTap: () => context
                                          .push('/shop/product/${product.id}'),
                                    );
                                  },
                                ),
                                if (_loadMoreError != null) ...[
                                  const SizedBox(height: 16),
                                  Text(
                                    _loadMoreError!,
                                    style: AppType.body(13, color: AppColors.danger),
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () => _loadNextPage(
                                      response.pagination.totalPages,
                                    ),
                                    child: const Text('Retry'),
                                  ),
                                ] else if (hasMorePages) ...[
                                  const SizedBox(height: 20),
                                  AppButton(
                                    label: 'Load More',
                                    variant: AppButtonVariant.outline,
                                    showArrow: false,
                                    expand: false,
                                    isLoading: _isLoadingMore,
                                    onPressed: _isLoadingMore
                                        ? null
                                        : () => _loadNextPage(
                                              response.pagination.totalPages,
                                            ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 36)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StickyShopMastheadDelegate extends SliverPersistentHeaderDelegate {
  const _StickyShopMastheadDelegate({
    required this.topPadding,
    required this.wishlistCount,
    required this.cartCount,
    required this.isAuthenticated,
    required this.onFilter,
    required this.onWishlist,
    required this.onCart,
    required this.onAccount,
  });

  final double topPadding;
  final int wishlistCount;
  final int cartCount;
  final bool isAuthenticated;

  final VoidCallback onFilter;
  final VoidCallback onWishlist;
  final VoidCallback onCart;
  final VoidCallback onAccount;

  @override
  double get minExtent => topPadding + 56.0;

  @override
  double get maxExtent => topPadding + 56.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final isScrolled = overlapsContent || shrinkOffset > 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas,
        border: Border(
          bottom: BorderSide(
            color: isScrolled ? AppColors.hairlineDivider : Colors.transparent,
            width: 0.9,
          ),
        ),
      ),
      padding: EdgeInsets.only(top: topPadding),
      alignment: Alignment.center,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: SizedBox(
            height: 56,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/images/app_logo_transparent.png',
                          width: 24,
                          height: 24,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'WARDROBE SENSE',
                              style: AppType.label(
                                size: 12,
                                color: AppColors.primaryTypographyInk,
                                weight: FontWeight.w700,
                                tracking: 2.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CommerceIconButton(
                        key: const ValueKey('shop_filter_button'),
                        icon: Icons.tune_outlined,
                        tooltip: context.l10n.filterAndSortTooltip,
                        onPressed: onFilter,
                      ),
                      const SizedBox(width: 4),
                      _CommerceIconButton(
                        icon: Icons.favorite_border_rounded,
                        tooltip: context.l10n.wishlistTooltip,
                        badge: wishlistCount > 0 ? wishlistCount : null,
                        onPressed: onWishlist,
                      ),
                      const SizedBox(width: 4),
                      _CommerceIconButton(
                        icon: Icons.shopping_bag_outlined,
                        tooltip: context.l10n.shoppingBag,
                        badge: cartCount > 0 ? cartCount : null,
                        onPressed: onCart,
                      ),
                      const SizedBox(width: 4),
                      _CommerceIconButton(
                        key: const ValueKey('shop_account_button'),
                        icon: isAuthenticated
                            ? Icons.person_rounded
                            : Icons.person_outline_rounded,
                        tooltip: isAuthenticated ? 'Profile' : 'Sign In',
                        onPressed: onAccount,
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
        oldDelegate.cartCount != cartCount ||
        oldDelegate.isAuthenticated != isAuthenticated;
  }
}

class _ShopEditorialHeroBanner extends StatelessWidget {
  const _ShopEditorialHeroBanner({required this.onShopNow});

  final VoidCallback onShopNow;

  static const _heroImageUrl =
      'https://images.unsplash.com/photo-1489987707025-afc232f7ea0f?auto=format&fit=crop&w=1200&q=80';

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final bannerHeight = screenWidth >= 900 ? 290.0 : 240.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: SizedBox(
          height: bannerHeight,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.sageSurfaceTint,
                      AppColors.deepLuxuryAccent,
                    ],
                  ),
                ),
                child: Image.network(
                  _heroImageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      AppColors.deepLuxuryAccent.withValues(alpha: 0.78),
                      AppColors.deepLuxuryAccent.withValues(alpha: 0.32),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(screenWidth >= 900 ? 32 : 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'NEW SEASON',
                      style: AppType.label(
                        size: 10.5,
                        weight: FontWeight.w700,
                        tracking: 2.0,
                        color: AppColors.primaryCanvas.withValues(alpha: 0.92),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'The New Essentials',
                      style: AppType.heading(
                        screenWidth >= 900 ? 34 : 26,
                        weight: FontWeight.w600,
                        color: AppColors.primaryCanvas,
                        height: 1.08,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Discover the latest curated wardrobe edit.',
                      style: AppType.body(
                        13,
                        color: AppColors.primaryCanvas.withValues(alpha: 0.92),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Material(
                      color: AppColors.primaryCanvas,
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                      child: InkWell(
                        onTap: onShopNow,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          child: Text(
                            'SHOP NOW',
                            style: AppType.label(
                              size: 11,
                              weight: FontWeight.w700,
                              tracking: 1.4,
                              color: AppColors.deepLuxuryAccent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.curatedCommerceTitle,
            style: AppType.heading(34, weight: FontWeight.w600, color: AppColors.primaryTypographyInk, letterSpacing: -0.5, height: 1.08),
          ),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(minHeight: 46),
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              border: Border.all(
                color: AppColors.hairlineDivider,
                width: 0.9,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: TextField(
              key: const ValueKey('shop_search_field'),
              controller: searchController,
              onSubmitted: onSearchSubmitted,
              textInputAction: TextInputAction.search,
              style: AppType.body(13.5, color: AppColors.primaryTypographyInk),
              decoration: InputDecoration(
                hintText: context.l10n.searchCatalogHint,
                hintStyle: AppType.body(13.5, color: AppColors.secondaryMutedText),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.secondaryMutedText,
                  size: 20,
                ),
                suffixIcon: hasSearchText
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
                    : null,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommerceIconButton extends StatelessWidget {
  const _CommerceIconButton({
    super.key,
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
  Widget build(BuildContext context) {
    final semanticName = badge != null ? '$tooltip ($badge)' : tooltip;

    return Tooltip(
      message: tooltip,
      child: Pressable(
        semanticLabel: semanticName,
        focusRadius: AppRadius.xs,
        scale: 0.94,
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(AppRadius.xs),
                border: Border.all(
                  color: AppColors.controlBorder,
                  width: 0.9,
                ),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Center(
                    child: Icon(
                      icon,
                      color: AppColors.deepLuxuryAccent,
                      size: 19,
                    ),
                  ),
                  if (badge != null)
                    Positioned(
                      top: -5,
                      right: -5,
                      child: _CountBadge(value: badge!),
                    ),
                ],
              ),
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
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.deepLuxuryAccent,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.primaryCanvas, width: 1.2),
      ),
      alignment: Alignment.center,
      child: Text(
        value > 99 ? '99+' : '$value',
        style: AppType.label(size: 9.5, color: AppColors.primaryCanvas, weight: FontWeight.w700),
      ),
    );
  }
}

class _RecommendedRail extends ConsumerWidget {
  const _RecommendedRail({required this.asyncValue});

  final AsyncValue<dynamic> asyncValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return asyncValue.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (recommended) {
        if (recommended.isEmpty) return const SizedBox.shrink();

        const railCardWidth = 170.0;
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final railHeight =
            railCardWidth * (4 / 3) + 86.0 * textScale.clamp(1.0, 1.45);

        return Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.curatedForYourWardrobe,
                        style: AppType.label(
                          size: 11,
                          weight: FontWeight.w700,
                          tracking: 1.2,
                          color: AppColors.primaryTypographyInk,
                        ),
                      ),
                    ),
                    Text(
                      '${recommended.length} ${recommended.length == 1 ? 'piece' : 'pieces'}',
                      style: AppType.label(
                        size: 11,
                        weight: FontWeight.w600,
                        tracking: 0.6,
                        color: AppColors.secondaryMutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: railHeight,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: recommended.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final product = recommended[index];
                    return SizedBox(
                      width: railCardWidth,
                      child: ProductCard(
                        product: product,
                        onTap: () =>
                            context.push('/shop/product/${product.id}'),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ShopFilterHeader extends StatelessWidget {
  const _ShopFilterHeader({required this.onFilter});

  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 20, 6),
      child: Row(
        children: [
          const Expanded(child: SizedBox(height: 44, child: CategoryChipBar())),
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
    return Tooltip(
      message: 'Filter & Sort',
      child: Pressable(
        onTap: onPressed,
        semanticLabel: 'Filter and sort catalog',
        focusRadius: AppRadius.xs,
        scale: 0.94,
        child: SizedBox(
          height: 44,
          width: 44,
          child: Center(
            child: Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(AppRadius.xs),
                border: Border.all(
                  color: AppColors.controlBorder,
                  width: 0.9,
                ),
              ),
              child: const Icon(
                Icons.filter_list_rounded,
                color: AppColors.deepLuxuryAccent,
                size: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
              style: AppType.label(
                size: 11.5,
                weight: FontWeight.w700,
                tracking: 1.5,
                color: AppColors.primaryTypographyInk,
              ),
            ),
          ),
          if (itemCount > 0)
            Text(
              '$itemCount PIECES',
              style: AppType.label(
                size: 11,
                weight: FontWeight.w600,
                tracking: 0.9,
                color: AppColors.secondaryMutedText,
              ),
            ),
        ],
      ),
    );
  }
}

class _ProductSkeleton extends StatelessWidget {
  const _ProductSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              border: Border.all(color: AppColors.hairlineDivider),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(width: 80, height: 11, color: AppColors.secondarySurface),
        const SizedBox(height: 5),
        Container(width: 130, height: 14, color: AppColors.secondarySurface),
        const SizedBox(height: 5),
        Container(width: 72, height: 12, color: AppColors.secondarySurface),
      ],
    );
  }
}
