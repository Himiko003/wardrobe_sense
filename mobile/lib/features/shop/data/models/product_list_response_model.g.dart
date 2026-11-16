// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_list_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductPaginationModel _$ProductPaginationModelFromJson(
  Map<String, dynamic> json,
) => _ProductPaginationModel(
  page: (json['page'] as num).toInt(),
  limit: (json['limit'] as num).toInt(),
  total: (json['total'] as num).toInt(),
  totalPages: (json['totalPages'] as num).toInt(),
);

Map<String, dynamic> _$ProductPaginationModelToJson(
  _ProductPaginationModel instance,
) => <String, dynamic>{
  'page': instance.page,
  'limit': instance.limit,
  'total': instance.total,
  'totalPages': instance.totalPages,
};

_ProductListResponseModel _$ProductListResponseModelFromJson(
  Map<String, dynamic> json,
) => _ProductListResponseModel(
  items: (json['items'] as List<dynamic>)
      .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: ProductPaginationModel.fromJson(
    json['pagination'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$ProductListResponseModelToJson(
  _ProductListResponseModel instance,
) => <String, dynamic>{
  'items': instance.items,
  'pagination': instance.pagination,
};
