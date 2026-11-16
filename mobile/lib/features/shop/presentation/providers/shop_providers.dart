import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/catalog_remote_data_source.dart';
import '../../data/models/brand_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/product_compatibility_model.dart';
import '../../data/models/product_list_response_model.dart';
import '../../data/models/product_model.dart';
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
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getRecommendedProducts(limit: 8);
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

  void setSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      state = state.copyWith(clearSearch: true, page: 1);
    } else {
      state = state.copyWith(search: trimmed, page: 1);
    }
  }

  void setSort(String sort) {
    state = state.copyWith(sort: sort, page: 1);
  }

  void setPriceRange(double? min, double? max) {
    state = state.copyWith(
      minPrice: min,
      clearMinPrice: min == null,
      maxPrice: max,
      clearMaxPrice: max == null,
      page: 1,
    );
  }

  void reset() {
    state = const ProductFilterState();
  }
}

final productFilterProvider =
    NotifierProvider<ProductFilterNotifier, ProductFilterState>(
  ProductFilterNotifier.new,
);

final catalogProductsProvider =
    FutureProvider<ProductListResponseModel>((ref) async {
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
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getProductByIdOrSlug(idOrSlug);
});

final productCompatibilityProvider = FutureProvider.family<
    ProductCompatibilityModel, String>((ref, productId) async {
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getProductCompatibility(productId);
});

class WishlistNotifier extends AsyncNotifier<List<WishlistItemModel>> {
  @override
  Future<List<WishlistItemModel>> build() async {
    final repo = ref.watch(catalogRepositoryProvider);
    return repo.getWishlist();
  }

  Future<void> toggleWishlist(ProductModel product) async {
    final repo = ref.read(catalogRepositoryProvider);
    final currentList = state.value ?? <WishlistItemModel>[];
    final isCurrentlyInList =
        currentList.any((item) => item.productId == product.id);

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
      // Sync real state
      ref.invalidateSelf();
      ref.invalidate(recommendedProductsProvider);
      ref.invalidate(catalogProductsProvider);
    } catch (e, st) {
      // Rollback on failure
      state = AsyncError(e, st);
      ref.invalidateSelf();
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

