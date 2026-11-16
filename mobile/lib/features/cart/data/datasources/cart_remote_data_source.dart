import 'package:dio/dio.dart';
import '../models/cart_model.dart';

abstract interface class CartRemoteDataSource {
  Future<CartModel> getCart();
  Future<CartModel> addItem({
    required String productId,
    required String variantId,
    required int quantity,
  });
  Future<CartModel> updateItem({
    required String cartItemId,
    required int quantity,
  });
  Future<CartModel> removeItem(String cartItemId);
  Future<CartModel> clearCart();
  Future<Map<String, dynamic>> validateCart();
}

final class DioCartRemoteDataSource implements CartRemoteDataSource {
  DioCartRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<CartModel> getCart() async {
    final response = await _dio.get('/cart');
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<CartModel> addItem({
    required String productId,
    required String variantId,
    required int quantity,
  }) async {
    final response = await _dio.post(
      '/cart/items',
      data: {
        'productId': productId,
        'variantId': variantId,
        'quantity': quantity,
      },
    );
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<CartModel> updateItem({
    required String cartItemId,
    required int quantity,
  }) async {
    final response = await _dio.patch(
      '/cart/items/$cartItemId',
      data: {
        'quantity': quantity,
      },
    );
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<CartModel> removeItem(String cartItemId) async {
    final response = await _dio.delete('/cart/items/$cartItemId');
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<CartModel> clearCart() async {
    final response = await _dio.delete('/cart');
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Map<String, dynamic>> validateCart() async {
    final response = await _dio.post('/cart/validate');
    return response.data as Map<String, dynamic>;
  }
}

