import 'package:dio/dio.dart';

import '../../../../core/network/api_exceptions.dart';
import '../models/checkout_quote_model.dart';
import '../models/order_model.dart';
import '../models/shipping_quote_model.dart';
import '../models/user_address_model.dart';

abstract interface class CheckoutRemoteDataSource {
  Future<List<UserAddressModel>> getAddresses();
  Future<UserAddressModel> createAddress(Map<String, dynamic> data);
  Future<UserAddressModel> updateAddress(
    String addressId,
    Map<String, dynamic> data,
  );
  Future<UserAddressModel> setDefaultAddress(String addressId);
  Future<void> deleteAddress(String addressId);

  Future<List<ShippingQuoteModel>> getShippingOptions(String addressId);
  Future<CheckoutQuoteModel> getQuote({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? voucherCode,
  });
  Future<OrderModel> createOrder({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? quoteId,
    String? notes,
    String? voucherCode,
  });

  Future<List<OrderModel>> getOrders();
  Future<OrderModel> getOrderById(String orderId);
  Future<OrderModel> cancelOrder(String orderId);
}

final class DioCheckoutRemoteDataSource implements CheckoutRemoteDataSource {
  DioCheckoutRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<List<UserAddressModel>> getAddresses() => _guard(() async {
        final response = await _dio.get<List<dynamic>>('/addresses');
        final list = response.data ?? const <dynamic>[];
        return list
            .map((e) => UserAddressModel.fromJson(e as Map<String, dynamic>))
            .toList(growable: false);
      });

  @override
  Future<UserAddressModel> createAddress(Map<String, dynamic> data) =>
      _guard(() async {
        final response =
            await _dio.post<Map<String, dynamic>>('/addresses', data: data);
        return UserAddressModel.fromJson(response.data!);
      });

  @override
  Future<UserAddressModel> updateAddress(
    String addressId,
    Map<String, dynamic> data,
  ) =>
      _guard(() async {
        final response = await _dio.patch<Map<String, dynamic>>(
          '/addresses/$addressId',
          data: data,
        );
        return UserAddressModel.fromJson(response.data!);
      });

  @override
  Future<UserAddressModel> setDefaultAddress(String addressId) =>
      _guard(() async {
        final response = await _dio.post<Map<String, dynamic>>(
          '/addresses/$addressId/default',
          data: const <String, dynamic>{},
        );
        return UserAddressModel.fromJson(response.data!);
      });

  @override
  Future<void> deleteAddress(String addressId) => _guard(() async {
        await _dio.delete<void>('/addresses/$addressId');
      });

  @override
  Future<List<ShippingQuoteModel>> getShippingOptions(String addressId) =>
      _guard(() async {
        final response = await _dio
            .get<List<dynamic>>('/checkout/shipping-options/$addressId');
        final list = response.data ?? const <dynamic>[];
        return list
            .map((e) => ShippingQuoteModel.fromJson(e as Map<String, dynamic>))
            .toList(growable: false);
      });

  @override
  Future<CheckoutQuoteModel> getQuote({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? voucherCode,
  }) =>
      _guard(() async {
        final response = await _dio.post<Map<String, dynamic>>(
          '/checkout/quote',
          data: <String, dynamic>{
            'addressId': addressId,
            'courierCode': courierCode,
            'serviceCode': serviceCode,
            if (voucherCode != null && voucherCode.trim().isNotEmpty)
              'voucherCode': voucherCode.trim().toUpperCase(),
          },
        );
        return CheckoutQuoteModel.fromJson(response.data!);
      });

  @override
  Future<OrderModel> createOrder({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? quoteId,
    String? notes,
    String? voucherCode,
  }) =>
      _guard(() async {
        final response = await _dio.post<Map<String, dynamic>>(
          '/checkout/orders',
          data: <String, dynamic>{
            'addressId': addressId,
            'courierCode': courierCode,
            'serviceCode': serviceCode,
            if (quoteId != null && quoteId.isNotEmpty) 'quoteId': quoteId,
            if (notes != null && notes.isNotEmpty) 'notes': notes,
            if (voucherCode != null && voucherCode.trim().isNotEmpty)
              'voucherCode': voucherCode.trim().toUpperCase(),
          },
        );
        return OrderModel.fromJson(_normalizeOrderJson(response.data!));
      });

  @override
  Future<List<OrderModel>> getOrders() => _guard(() async {
        final response = await _dio.get<List<dynamic>>('/orders');
        final list = response.data ?? const <dynamic>[];
        return list
            .map((e) => OrderModel.fromJson(_normalizeOrderJson(e as Map<String, dynamic>)))
            .toList(growable: false);
      });

  @override
  Future<OrderModel> getOrderById(String orderId) => _guard(() async {
        final response = await _dio.get<Map<String, dynamic>>('/orders/$orderId');
        return OrderModel.fromJson(_normalizeOrderJson(response.data!));
      });

  @override
  Future<OrderModel> cancelOrder(String orderId) => _guard(() async {
        final response = await _dio.post<Map<String, dynamic>>(
          '/orders/$orderId/cancel',
          data: const <String, dynamic>{},
        );
        return OrderModel.fromJson(_normalizeOrderJson(response.data!));
      });

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      final response = error.response;
      if (response != null) {
        throw ApiException.fromResponseData(
          response.statusCode ?? 500,
          response.data,
        );
      }
      throw ApiException(
        statusCode: 0,
        message: error.message ?? 'Network request failed. Check your connection.',
        error: error.type.name,
      );
    }
  }

  /// Normalizes both mapped `/orders` DTOs and raw Prisma `/checkout/orders` records
  /// (where Prisma Decimal fields serialize as numeric strings and item fields use `*Snapshot` keys).
  static Map<String, dynamic> _normalizeOrderJson(Map<String, dynamic> raw) {
    final normalized = Map<String, dynamic>.from(raw);
    normalized['subtotal'] = _asNum(raw['subtotal']) ?? 0;
    normalized['shippingFee'] = _asNum(raw['shippingFee']) ?? 0;
    normalized['discountAmount'] = _asNum(raw['discountAmount']) ?? 0;
    normalized['totalAmount'] = _asNum(raw['totalAmount']) ?? 0;
    normalized['shippingProvider'] ??= 'STANDARD';
    normalized['shippingService'] ??= 'REG';
    normalized['shippingAddress'] ??= raw['shippingAddressSnapshot'];

    final rawItems = raw['items'];
    if (rawItems is List) {
      normalized['items'] = rawItems
          .whereType<Map<String, dynamic>>()
          .map(_normalizeOrderItemJson)
          .toList(growable: false);
    }
    return normalized;
  }

  static Map<String, dynamic> _normalizeOrderItemJson(Map<String, dynamic> raw) {
    final item = Map<String, dynamic>.from(raw);
    item['productName'] ??= raw['productNameSnapshot'] ?? 'Product';
    item['productSlug'] ??= raw['productSlugSnapshot'] ?? '';
    item['sku'] ??= raw['variantSkuSnapshot'] ?? '';
    item['size'] ??= raw['variantSizeSnapshot'] ?? 'STD';
    item['color'] ??= raw['variantColorSnapshot'];
    item['imageUrl'] ??= raw['imageUrlSnapshot'];
    item['unitPrice'] = _asNum(raw['unitPrice']) ?? 0;
    item['subtotal'] = _asNum(raw['subtotal']) ?? 0;
    return item;
  }

  static num? _asNum(Object? value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value);
    return null;
  }
}
