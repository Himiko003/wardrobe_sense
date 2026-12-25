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
abstract class OrderPaymentSummaryModel with _$OrderPaymentSummaryModel {
  const factory OrderPaymentSummaryModel({
    required String id,
    required String referenceId,
    required String provider,
    required String status,
    int? attemptNumber,
    String? hostedUrl,
    DateTime? expiresAt,
    DateTime? paidAt,
    String? failureReason,
  }) = _OrderPaymentSummaryModel;

  factory OrderPaymentSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$OrderPaymentSummaryModelFromJson(json);
}

@freezed
abstract class OrderShipmentSummaryModel with _$OrderShipmentSummaryModel {
  const factory OrderShipmentSummaryModel({
    required String id,
    @Default('MOCK') String provider,
    String? courierCode,
    String? serviceCode,
    required String status,
    String? trackingNumber,
    @Default(true) bool isSimulated,
    String? etd,
    @Default(<Map<String, dynamic>>[]) List<Map<String, dynamic>> trackingEvents,
    DateTime? shippedAt,
    DateTime? deliveredAt,
  }) = _OrderShipmentSummaryModel;

  factory OrderShipmentSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$OrderShipmentSummaryModelFromJson(json);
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
    int? shippingWeightGrams,
    String? shippingEtd,
    OrderShipmentSummaryModel? shipment,
    Map<String, dynamic>? shippingAddress,
    String? notes,
    @Default(<OrderItemModel>[]) List<OrderItemModel> items,
    int? itemsCount,
    String? firstItemName,
    String? firstItemImage,
    DateTime? paymentExpiresAt,
    DateTime? paidAt,
    DateTime? cancelledAt,
    OrderPaymentSummaryModel? latestPayment,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _OrderModel;

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);

  double get totalAmountDouble => totalAmount.toDouble();
}
