// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderItemModel _$OrderItemModelFromJson(Map<String, dynamic> json) =>
    _OrderItemModel(
      id: json['id'] as String,
      productId: json['productId'] as String,
      variantId: json['variantId'] as String,
      productName: json['productName'] as String,
      productSlug: json['productSlug'] as String,
      sku: json['sku'] as String,
      size: json['size'] as String,
      color: json['color'] as String?,
      unitPrice: json['unitPrice'] as num,
      quantity: (json['quantity'] as num).toInt(),
      subtotal: json['subtotal'] as num,
      imageUrl: json['imageUrl'] as String?,
    );

Map<String, dynamic> _$OrderItemModelToJson(_OrderItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'variantId': instance.variantId,
      'productName': instance.productName,
      'productSlug': instance.productSlug,
      'sku': instance.sku,
      'size': instance.size,
      'color': instance.color,
      'unitPrice': instance.unitPrice,
      'quantity': instance.quantity,
      'subtotal': instance.subtotal,
      'imageUrl': instance.imageUrl,
    };

_OrderPaymentSummaryModel _$OrderPaymentSummaryModelFromJson(
  Map<String, dynamic> json,
) => _OrderPaymentSummaryModel(
  id: json['id'] as String,
  referenceId: json['referenceId'] as String,
  provider: json['provider'] as String,
  status: json['status'] as String,
  attemptNumber: (json['attemptNumber'] as num?)?.toInt(),
  hostedUrl: json['hostedUrl'] as String?,
  expiresAt: json['expiresAt'] == null
      ? null
      : DateTime.parse(json['expiresAt'] as String),
  paidAt: json['paidAt'] == null
      ? null
      : DateTime.parse(json['paidAt'] as String),
  failureReason: json['failureReason'] as String?,
);

Map<String, dynamic> _$OrderPaymentSummaryModelToJson(
  _OrderPaymentSummaryModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'referenceId': instance.referenceId,
  'provider': instance.provider,
  'status': instance.status,
  'attemptNumber': instance.attemptNumber,
  'hostedUrl': instance.hostedUrl,
  'expiresAt': instance.expiresAt?.toIso8601String(),
  'paidAt': instance.paidAt?.toIso8601String(),
  'failureReason': instance.failureReason,
};

_OrderShipmentSummaryModel _$OrderShipmentSummaryModelFromJson(
  Map<String, dynamic> json,
) => _OrderShipmentSummaryModel(
  id: json['id'] as String,
  provider: json['provider'] as String? ?? 'MOCK',
  courierCode: json['courierCode'] as String?,
  serviceCode: json['serviceCode'] as String?,
  status: json['status'] as String,
  trackingNumber: json['trackingNumber'] as String?,
  isSimulated: json['isSimulated'] as bool? ?? true,
  etd: json['etd'] as String?,
  trackingEvents:
      (json['trackingEvents'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList() ??
      const <Map<String, dynamic>>[],
  shippedAt: json['shippedAt'] == null
      ? null
      : DateTime.parse(json['shippedAt'] as String),
  deliveredAt: json['deliveredAt'] == null
      ? null
      : DateTime.parse(json['deliveredAt'] as String),
);

Map<String, dynamic> _$OrderShipmentSummaryModelToJson(
  _OrderShipmentSummaryModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'provider': instance.provider,
  'courierCode': instance.courierCode,
  'serviceCode': instance.serviceCode,
  'status': instance.status,
  'trackingNumber': instance.trackingNumber,
  'isSimulated': instance.isSimulated,
  'etd': instance.etd,
  'trackingEvents': instance.trackingEvents,
  'shippedAt': instance.shippedAt?.toIso8601String(),
  'deliveredAt': instance.deliveredAt?.toIso8601String(),
};

_OrderModel _$OrderModelFromJson(Map<String, dynamic> json) => _OrderModel(
  id: json['id'] as String,
  orderNumber: json['orderNumber'] as String,
  status: json['status'] as String,
  currency: json['currency'] as String? ?? 'IDR',
  subtotal: json['subtotal'] as num,
  shippingFee: json['shippingFee'] as num,
  discountAmount: json['discountAmount'] as num? ?? 0,
  totalAmount: json['totalAmount'] as num,
  shippingProvider: json['shippingProvider'] as String,
  shippingService: json['shippingService'] as String,
  shippingWeightGrams: (json['shippingWeightGrams'] as num?)?.toInt(),
  shippingEtd: json['shippingEtd'] as String?,
  shipment: json['shipment'] == null
      ? null
      : OrderShipmentSummaryModel.fromJson(
          json['shipment'] as Map<String, dynamic>,
        ),
  shippingAddress: json['shippingAddress'] as Map<String, dynamic>?,
  notes: json['notes'] as String?,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <OrderItemModel>[],
  itemsCount: (json['itemsCount'] as num?)?.toInt(),
  firstItemName: json['firstItemName'] as String?,
  firstItemImage: json['firstItemImage'] as String?,
  paymentExpiresAt: json['paymentExpiresAt'] == null
      ? null
      : DateTime.parse(json['paymentExpiresAt'] as String),
  paidAt: json['paidAt'] == null
      ? null
      : DateTime.parse(json['paidAt'] as String),
  cancelledAt: json['cancelledAt'] == null
      ? null
      : DateTime.parse(json['cancelledAt'] as String),
  latestPayment: json['latestPayment'] == null
      ? null
      : OrderPaymentSummaryModel.fromJson(
          json['latestPayment'] as Map<String, dynamic>,
        ),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$OrderModelToJson(_OrderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderNumber': instance.orderNumber,
      'status': instance.status,
      'currency': instance.currency,
      'subtotal': instance.subtotal,
      'shippingFee': instance.shippingFee,
      'discountAmount': instance.discountAmount,
      'totalAmount': instance.totalAmount,
      'shippingProvider': instance.shippingProvider,
      'shippingService': instance.shippingService,
      'shippingWeightGrams': instance.shippingWeightGrams,
      'shippingEtd': instance.shippingEtd,
      'shipment': instance.shipment,
      'shippingAddress': instance.shippingAddress,
      'notes': instance.notes,
      'items': instance.items,
      'itemsCount': instance.itemsCount,
      'firstItemName': instance.firstItemName,
      'firstItemImage': instance.firstItemImage,
      'paymentExpiresAt': instance.paymentExpiresAt?.toIso8601String(),
      'paidAt': instance.paidAt?.toIso8601String(),
      'cancelledAt': instance.cancelledAt?.toIso8601String(),
      'latestPayment': instance.latestPayment,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
