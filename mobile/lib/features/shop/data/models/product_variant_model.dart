import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_variant_model.freezed.dart';
part 'product_variant_model.g.dart';

@freezed
abstract class ProductVariantModel with _$ProductVariantModel {
  const factory ProductVariantModel({
    required String id,
    required String productId,
    required String sku,
    required String size,
    String? color,
    dynamic priceOverride,
    @Default(0) int inventoryQuantity,
    @Default(0) int reservedQuantity,
    @Default(true) bool isAvailable,
  }) = _ProductVariantModel;

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) =>
      _$ProductVariantModelFromJson(json);
}

extension ProductVariantModelX on ProductVariantModel {
  int get availableStock =>
      (inventoryQuantity - reservedQuantity).clamp(0, inventoryQuantity);

  bool get isPurchasable => isAvailable && availableStock > 0;

  double? get parsedPriceOverride {
    final raw = priceOverride;
    if (raw == null) return null;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString());
  }
}

