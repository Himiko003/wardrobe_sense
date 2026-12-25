import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/catalog_remote_data_source.dart';
import '../../data/models/brand_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/product_compatibility_model.dart';
import '../../data/models/product_list_response_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/product_review_model.dart';
import '../../data/models/wishlist_item_model.dart';
import '../../data/repositories/catalog_repository.dart';

final catalogRemoteDataSourceProvider =
    Provider<CatalogRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return DioCatalogRemoteDataSource(apiClient.dio);
});

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  final remote = ref.watch(catalogRemoteDataSourceProvider);
  return DefaultCatalogRepository(remote);
});

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getCategories();
});

final brandsProvider = FutureProvider<List<BrandModel>>((ref) async {
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getBrands();
});

final recommendedProductsProvider =
    FutureProvider<List<ProductModel>>((ref) async {
  final authState = ref.watch(authControllerProvider);
  if (authState is! AuthStateAuthenticated) {
    return const <ProductModel>[];
  }
  final requestUserId = authState.userId;
  final repo = ref.watch(catalogRepositoryProvider);
  final result = await repo.getRecommendedProducts(limit: 8);
  if (ref.read(authControllerProvider).userId != requestUserId) {
    return const <ProductModel>[];
  }
  return result;
});

class ProductFilterState {
  const ProductFilterState({
    this.category,
    this.brand,
    this.style,
    this.minPrice,
    this.maxPrice,
    this.search,
    this.sort = 'featured',
    this.page = 1,
  });

  final String? category;
  final String? brand;
  final String? style;
  final double? minPrice;
  final double? maxPrice;
  final String? search;
  final String sort;
  final int page;

  bool get hasActiveFilters =>
      category != null ||
      brand != null ||
      style != null ||
      minPrice != null ||
      maxPrice != null ||
      sort != 'featured';

  ProductFilterState copyWith({
    String? category,
    bool clearCategory = false,
    String? brand,
    bool clearBrand = false,
    String? style,
    bool clearStyle = false,
    double? minPrice,
    bool clearMinPrice = false,
    double? maxPrice,
    bool clearMaxPrice = false,
    String? search,
    bool clearSearch = false,
    String? sort,
    int? page,
  }) {
    return ProductFilterState(
      category: clearCategory ? null : (category ?? this.category),
      brand: clearBrand ? null : (brand ?? this.brand),
      style: clearStyle ? null : (style ?? this.style),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      search: clearSearch ? null : (search ?? this.search),
      sort: sort ?? this.sort,
      page: page ?? this.page,
    );
  }
}

class ProductFilterNotifier extends Notifier<ProductFilterState> {
  @override
  ProductFilterState build() => const ProductFilterState();

  void setCategory(String? category) {
    if (category == null ||
        category.trim().isEmpty ||
        category.toLowerCase() == 'all') {
      state = state.copyWith(clearCategory: true, page: 1);
    } else if (state.category == category) {
      state = state.copyWith(clearCategory: true, page: 1);
    } else {
      state = state.copyWith(category: category, page: 1);
    }
  }

  void setBrand(String? brand) {
    if (brand == null || brand.trim().isEmpty) {
      state = state.copyWith(clearBrand: true, page: 1);
    } else if (state.brand == brand) {
      state = state.copyWith(clearBrand: true, page: 1);
    } else {
      state = state.copyWith(brand: brand, page: 1);
    }
  }

  void setSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      if (state.search == null) return;
      state = state.copyWith(clearSearch: true, page: 1);
    } else {
      if (state.search == trimmed) return;
      state = state.copyWith(search: trimmed, page: 1);
    }
  }

  void setSort(String sort) {
    state = state.copyWith(sort: sort, page: 1);
  }

  void setPriceRange(double? min, double? max) {
    final safeMin = min != null && min < 0 ? 0.0 : min;
    final safeMax = max != null && max < 0 ? 0.0 : max;
    if (safeMin != null && safeMax != null && safeMin > safeMax) {
      return;
    }
    state = state.copyWith(
      minPrice: safeMin,
      clearMinPrice: safeMin == null,
      maxPrice: safeMax,
      clearMaxPrice: safeMax == null,
      page: 1,
    );
  }

  void reset() {
    state = ProductFilterState(search: state.search);
  }
}

final productFilterProvider =
    NotifierProvider<ProductFilterNotifier, ProductFilterState>(
  ProductFilterNotifier.new,
);

final catalogProductsProvider =
    FutureProvider<ProductListResponseModel>((ref) async {
  // Watch userId so personalized isWishlisted flags refresh across account switches.
  ref.watch(authControllerProvider.select((s) => s.userId));
  final repo = ref.watch(catalogRepositoryProvider);
  final filter = ref.watch(productFilterProvider);

  return repo.getProducts(
    category: filter.category,
    brand: filter.brand,
    style: filter.style,
    minPrice: filter.minPrice,
    maxPrice: filter.maxPrice,
    search: filter.search,
    sort: filter.sort,
    page: filter.page,
    limit: 20,
  );
});

final productDetailProvider =
    FutureProvider.family<ProductModel, String>((ref, idOrSlug) async {
  ref.watch(authControllerProvider.select((s) => s.userId));
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getProductByIdOrSlug(idOrSlug);
});

final productCompatibilityProvider = FutureProvider.family<
    ProductCompatibilityModel, String>((ref, productId) async {
  final authState = ref.watch(authControllerProvider);
  if (authState is! AuthStateAuthenticated) {
    throw StateError('Authentication required for product compatibility.');
  }
  final requestUserId = authState.userId;
  final repo = ref.watch(catalogRepositoryProvider);
  final result = await repo.getProductCompatibility(productId);
  if (ref.read(authControllerProvider).userId != requestUserId) {
    throw StateError('Session changed during compatibility request.');
  }
  return result;
});

class WishlistNotifier extends AsyncNotifier<List<WishlistItemModel>> {
  final Set<String> _inFlightProductIds = <String>{};

  @override
  Future<List<WishlistItemModel>> build() async {
    final authState = ref.watch(authControllerProvider);
    if (authState is! AuthStateAuthenticated) {
      return const <WishlistItemModel>[];
    }
    final requestUserId = authState.userId;
    final repo = ref.watch(catalogRepositoryProvider);
    final items = await repo.getWishlist();
    if (ref.read(authControllerProvider).userId != requestUserId) {
      return const <WishlistItemModel>[];
    }
    return items;
  }

  Future<void> toggleWishlist(ProductModel product) async {
    final authState = ref.read(authControllerProvider);
    if (authState is! AuthStateAuthenticated) {
      throw StateError('Please sign in to update your wishlist.');
    }
    if (_inFlightProductIds.contains(product.id)) {
      return;
    }

    _inFlightProductIds.add(product.id);
    final requestUserId = authState.userId;
    final repo = ref.read(catalogRepositoryProvider);
    final currentList = state.value ?? <WishlistItemModel>[];
    final previousItem = currentList
        .where((item) => item.productId == product.id)
        .firstOrNull;
    final isCurrentlyInList = previousItem != null;

    // Optimistic local update
    if (isCurrentlyInList) {
      state = AsyncData(
        currentList
            .where((item) => item.productId != product.id)
            .toList(growable: false),
      );
    } else {
      final optimisticItem = WishlistItemModel(
        id: 'opt_${DateTime.now().millisecondsSinceEpoch}',
        productId: product.id,
        addedAt: DateTime.now(),
        product: product.copyWith(isWishlisted: true),
      );
      state = AsyncData([optimisticItem, ...currentList]);
    }

    try {
      await repo.toggleWishlist(product.id, isCurrentlyInList);
      if (!ref.mounted ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      ref.invalidateSelf();
      ref.invalidate(recommendedProductsProvider);
      ref.invalidate(catalogProductsProvider);
    } catch (e) {
      if (!ref.mounted ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      // Rollback ONLY this product on the latest list so concurrent toggles to other products stay intact.
      final latestList = state.value ?? <WishlistItemModel>[];
      if (isCurrentlyInList) {
        final alreadyPresent =
            latestList.any((item) => item.productId == product.id);
        state = AsyncData(
          alreadyPresent ? latestList : [previousItem, ...latestList],
        );
      } else {
        state = AsyncData(
          latestList
              .where((item) => item.productId != product.id)
              .toList(growable: false),
        );
      }
      rethrow;
    } finally {
      _inFlightProductIds.remove(product.id);
    }
  }

  bool isProductWishlisted(String productId) {
    return state.value?.any((item) => item.productId == productId) ?? false;
  }
}

final wishlistNotifierProvider =
    AsyncNotifierProvider<WishlistNotifier, List<WishlistItemModel>>(
  WishlistNotifier.new,
);

final productReviewsProvider = FutureProvider.autoDispose
    .family<ProductReviewsSummaryModel, String>((ref, idOrSlug) async {
  ref.watch(authControllerProvider.select((s) => s.userId));
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getProductReviews(idOrSlug);
});

final orderItemReviewProvider = FutureProvider.autoDispose.family<
    ProductReviewsSummaryModel,
    ({String productId, String orderId})>((ref, params) async {
  ref.watch(authControllerProvider.select((s) => s.userId));
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getProductReviews(params.productId, orderId: params.orderId);
});
