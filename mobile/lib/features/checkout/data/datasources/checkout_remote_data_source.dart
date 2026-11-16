import 'package:dio/dio.dart';
import '../models/checkout_quote_model.dart';
import '../models/order_model.dart';
import '../models/shipping_quote_model.dart';
import '../models/user_address_model.dart';

abstract interface class CheckoutRemoteDataSource {
  Future<List<UserAddressModel>> getAddresses();
  Future<UserAddressModel> createAddress(Map<String, dynamic> data);
  Future<UserAddressModel> setDefaultAddress(String addressId);
  Future<void> deleteAddress(String addressId);

  Future<List<ShippingQuoteModel>> getShippingOptions(String addressId);
  Future<CheckoutQuoteModel> getQuote({
    required String addressId,
    required String courierCode,
    required String serviceCode,
  });
  Future<OrderModel> createOrder({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? notes,
  });

  Future<List<OrderModel>> getOrders();
  Future<OrderModel> getOrderById(String orderId);
  Future<OrderModel> cancelOrder(String orderId);
}

final class DioCheckoutRemoteDataSource implements CheckoutRemoteDataSource {
  DioCheckoutRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<List<UserAddressModel>> getAddresses() async {
    final response = await _dio.get('/addresses');
    final list = response.data as List<dynamic>;
    return list
        .map((e) => UserAddressModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<UserAddressModel> createAddress(Map<String, dynamic> data) async {
    final response = await _dio.post('/addresses', data: data);
    return UserAddressModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<UserAddressModel> setDefaultAddress(String addressId) async {
    final response = await _dio.post('/addresses/$addressId/default');
    return UserAddressModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    await _dio.delete('/addresses/$addressId');
  }

  @override
  Future<List<ShippingQuoteModel>> getShippingOptions(String addressId) async {
    final response = await _dio.get('/checkout/shipping-options/$addressId');
    final list = response.data as List<dynamic>;
    return list
        .map((e) => ShippingQuoteModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<CheckoutQuoteModel> getQuote({
    required String addressId,
    required String courierCode,
    required String serviceCode,
  }) async {
    final response = await _dio.post(
      '/checkout/quote',
      data: {
        'addressId': addressId,
        'courierCode': courierCode,
        'serviceCode': serviceCode,
      },
    );
    return CheckoutQuoteModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<OrderModel> createOrder({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? notes,
  }) async {
    final response = await _dio.post(
      '/checkout/orders',
      data: {
        'addressId': addressId,
        'courierCode': courierCode,
        'serviceCode': serviceCode,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
    return OrderModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<OrderModel>> getOrders() async {
    final response = await _dio.get('/orders');
    final list = response.data as List<dynamic>;
    return list
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<OrderModel> getOrderById(String orderId) async {
    final response = await _dio.get('/orders/$orderId');
    return OrderModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<OrderModel> cancelOrder(String orderId) async {
    final response = await _dio.post('/orders/$orderId/cancel');
    return OrderModel.fromJson(response.data as Map<String, dynamic>);
  }
}

