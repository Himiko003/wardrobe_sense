import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart_item_model.freezed.dart';
part 'cart_item_model.g.dart';

@freezed
abstract class CartItemModel with _$CartItemModel {
  const CartItemModel._();

  const factory CartItemModel({
    required String id,
    required String productId,
    required String productName,
    required String productSlug,
    required String brandName,
    required String categoryName,
    String? imageUrl,
    required String variantId,
    required String sku,
    required String size,
    String? color,
    required num unitPrice,
    required int quantity,
    required num lineTotal,
    @Default(0) int availableStock,
    @Default(true) bool isAvailable,
    DateTime? createdAt,
  }) = _CartItemModel;

  factory CartItemModel.fromJson(Map<String, dynamic> json) =>
      _$CartItemModelFromJson(json);

  double get unitPriceDouble => unitPrice.toDouble();
  double get lineTotalDouble => lineTotal.toDouble();
}

