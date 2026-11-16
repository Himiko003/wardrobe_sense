import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_model.freezed.dart';
part 'order_model.g.dart';

@freezed
abstract class OrderItemModel with _$OrderItemModel {
  const factory OrderItemModel({
    required String id,
    required String productId,
    required String variantId,
    required String productName,
    required String productSlug,
    required String sku,
    required String size,
    String? color,
    required num unitPrice,
    required int quantity,
    required num subtotal,
    String? imageUrl,
  }) = _OrderItemModel;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) =>
      _$OrderItemModelFromJson(json);
}

@freezed
abstract class OrderModel with _$OrderModel {
  const OrderModel._();

  const factory OrderModel({
    required String id,
    required String orderNumber,
    required String status,
    @Default('IDR') String currency,
    required num subtotal,
    required num shippingFee,
    @Default(0) num discountAmount,
    required num totalAmount,
    required String shippingProvider,
    required String shippingService,
    Map<String, dynamic>? shippingAddress,
    String? notes,
    @Default(<OrderItemModel>[]) List<OrderItemModel> items,
    int? itemsCount,
    String? firstItemName,
    String? firstItemImage,
    DateTime? createdAt,
  }) = _OrderModel;

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);

  double get totalAmountDouble => totalAmount.toDouble();
}

