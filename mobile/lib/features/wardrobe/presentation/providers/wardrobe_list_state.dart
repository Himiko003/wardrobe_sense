import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/models/wardrobe_item_model.dart';

part 'wardrobe_list_state.freezed.dart';

@freezed
abstract class WardrobeListState with _$WardrobeListState {
  const factory WardrobeListState({
    @Default(<WardrobeItemModel>[])
    List<WardrobeItemModel> items,
    @Default(1) int page,
    @Default(20) int limit,
    @Default(0) int total,
    @Default(0) int totalPages,
    String? q,
    String? category,
    String? status,
    bool? isFavorite,
    @Default('createdAt') String sortBy,
    @Default('desc') String sortOrder,
    @Default(false) bool isRefreshing,
    @Default(false) bool isLoadingMore,
    String? operationError,
  }) = _WardrobeListState;

  const WardrobeListState._();

  bool get hasMore => page < totalPages;
}