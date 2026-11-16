import '../datasources/cart_remote_data_source.dart';
import '../models/cart_model.dart';

abstract interface class CartRepository {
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

final class DefaultCartRepository implements CartRepository {
  DefaultCartRepository(this._remote);

  final CartRemoteDataSource _remote;

  @override
  Future<CartModel> getCart() => _remote.getCart();

  @override
  Future<CartModel> addItem({
    required String productId,
    required String variantId,
    required int quantity,
  }) =>
      _remote.addItem(
        productId: productId,
        variantId: variantId,
        quantity: quantity,
      );

  @override
  Future<CartModel> updateItem({
    required String cartItemId,
    required int quantity,
  }) =>
      _remote.updateItem(
        cartItemId: cartItemId,
        quantity: quantity,
      );

  @override
  Future<CartModel> removeItem(String cartItemId) =>
      _remote.removeItem(cartItemId);

  @override
  Future<CartModel> clearCart() => _remote.clearCart();

  @override
  Future<Map<String, dynamic>> validateCart() => _remote.validateCart();
}

