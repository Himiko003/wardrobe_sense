import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/wardrobe_item_model.dart';
import '../../data/models/wardrobe_page_model.dart';
import '../../data/repositories/wardrobe_repository.dart';
import 'wardrobe_dependencies.dart';
import 'wardrobe_list_state.dart';

final class WardrobeListController
    extends AsyncNotifier<WardrobeListState> {
  WardrobeListController(this.userId);

  final String userId;

  WardrobeRepository get _repository =>
      ref.read(wardrobeRepositoryProvider);

  @override
  Future<WardrobeListState> build() {
    return _fetchPage(
      page: 1,
      q: null,
      category: null,
      status: null,
      isFavorite: null,
      sortBy: 'createdAt',
      sortOrder: 'desc',
    );
  }

  Future<void> refresh() async {
    final current = state.value;

    if (current == null) {
      state = const AsyncLoading<WardrobeListState>();

      try {
        state = AsyncData(
          await _fetchPage(
            page: 1,
            q: null,
            category: null,
            status: null,
            isFavorite: null,
            sortBy: 'createdAt',
            sortOrder: 'desc',
          ),
        );
      } catch (error, stackTrace) {
        state = AsyncError<WardrobeListState>(
          error,
          stackTrace,
        );
      }

      return;
    }

    state = AsyncData(
      current.copyWith(
        isRefreshing: true,
        operationError: null,
      ),
    );

    try {
      final refreshed = await _fetchPage(
        page: 1,
        q: current.q,
        category: current.category,
        status: current.status,
        isFavorite: current.isFavorite,
        sortBy: current.sortBy,
        sortOrder: current.sortOrder,
      );

      state = AsyncData(
        refreshed.copyWith(
          isRefreshing: false,
        ),
      );
    } catch (error) {
      state = AsyncData(
        current.copyWith(
          isRefreshing: false,
          operationError: error.toString(),
        ),
      );
    }
  }

  Future<void> loadMore() async {
    final current = state.value;

    if (current == null ||
        current.isLoadingMore ||
        !current.hasMore) {
      return;
    }

    state = AsyncData(
      current.copyWith(
        isLoadingMore: true,
        operationError: null,
      ),
    );

    try {
      final next = await _fetchPage(
        page: current.page + 1,
        q: current.q,
        category: current.category,
        status: current.status,
        isFavorite: current.isFavorite,
        sortBy: current.sortBy,
        sortOrder: current.sortOrder,
      );

      state = AsyncData(
        current.copyWith(
          items: _appendDistinct(
            current.items,
            next.items,
          ),
          page: next.page,
          limit: next.limit,
          total: next.total,
          totalPages: next.totalPages,
          isLoadingMore: false,
          operationError: null,
        ),
      );
    } catch (error) {
      state = AsyncData(
        current.copyWith(
          isLoadingMore: false,
          operationError: error.toString(),
        ),
      );
    }
  }

  Future<void> applyFilters({
    required String? q,
    required String? category,
    required String? status,
    required bool? isFavorite,
  }) async {
    final current = state.value;

    await _reload(
      q: q,
      category: category,
      status: status,
      isFavorite: isFavorite,
      sortBy: current?.sortBy ?? 'createdAt',
      sortOrder: current?.sortOrder ?? 'desc',
    );
  }

  Future<void> setSort({
    required String sortBy,
    required String sortOrder,
  }) async {
    final current = state.value;

    await _reload(
      q: current?.q,
      category: current?.category,
      status: current?.status,
      isFavorite: current?.isFavorite,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );
  }

  Future<void> clearFilters() async {
    final current = state.value;

    await _reload(
      q: null,
      category: null,
      status: null,
      isFavorite: null,
      sortBy: current?.sortBy ?? 'createdAt',
      sortOrder: current?.sortOrder ?? 'desc',
    );
  }

  Future<void> _reload({
    required String? q,
    required String? category,
    required String? status,
    required bool? isFavorite,
    required String sortBy,
    required String sortOrder,
  }) async {
    final current = state.value;

    if (current != null) {
      state = AsyncData(
        current.copyWith(
          isRefreshing: true,
          operationError: null,
        ),
      );
    } else {
      state = const AsyncLoading<WardrobeListState>();
    }

    try {
      state = AsyncData(
        await _fetchPage(
          page: 1,
          q: q,
          category: category,
          status: status,
          isFavorite: isFavorite,
          sortBy: sortBy,
          sortOrder: sortOrder,
        ),
      );
    } catch (error, stackTrace) {
      if (current == null) {
        state = AsyncError<WardrobeListState>(
          error,
          stackTrace,
        );
      } else {
        state = AsyncData(
          current.copyWith(
            isRefreshing: false,
            operationError: error.toString(),
          ),
        );
      }
    }
  }

  Future<WardrobeListState> _fetchPage({
    required int page,
    required String? q,
    required String? category,
    required String? status,
    required bool? isFavorite,
    required String sortBy,
    required String sortOrder,
  }) async {
    final WardrobePageModel result =
        await _repository.getItems(
      userId: userId,
      q: q,
      category: category,
      status: status,
      isFavorite: isFavorite,
      page: page,
      limit: 20,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );

    return WardrobeListState(
      items: result.items,
      page: result.page,
      limit: result.limit,
      total: result.total,
      totalPages: result.totalPages,
      q: q,
      category: category,
      status: status,
      isFavorite: isFavorite,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );
  }

  List<WardrobeItemModel> _appendDistinct(
    List<WardrobeItemModel> current,
    List<WardrobeItemModel> next,
  ) {
    final itemsById = <String, WardrobeItemModel>{
      for (final item in current) item.id: item,
    };

    for (final item in next) {
      itemsById[item.id] = item;
    }

    return itemsById.values.toList(growable: false);
  }
}

final wardrobeListControllerProvider =
    AsyncNotifierProvider.autoDispose.family<
        WardrobeListController,
        WardrobeListState,
        String>(
  WardrobeListController.new,
);