import 'package:freezed_annotation/freezed_annotation.dart';
import 'product_model.dart';

part 'product_list_response_model.freezed.dart';
part 'product_list_response_model.g.dart';

@freezed
abstract class ProductPaginationModel with _$ProductPaginationModel {
  const factory ProductPaginationModel({
    required int page,
    required int limit,
    required int total,
    required int totalPages,
  }) = _ProductPaginationModel;

  factory ProductPaginationModel.fromJson(Map<String, dynamic> json) =>
      _$ProductPaginationModelFromJson(json);
}

@freezed
abstract class ProductListResponseModel with _$ProductListResponseModel {
  const factory ProductListResponseModel({
    required List<ProductModel> items,
    required ProductPaginationModel pagination,
  }) = _ProductListResponseModel;

  factory ProductListResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ProductListResponseModelFromJson(json);
}

