import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/cart_remote_data_source.dart';
import '../../data/models/cart_model.dart';
import '../../data/repositories/cart_repository.dart';

final cartRemoteDataSourceProvider = Provider<CartRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return DioCartRemoteDataSource(apiClient.dio);
});

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  final remote = ref.watch(cartRemoteDataSourceProvider);
  return DefaultCartRepository(remote);
});

class CartNotifier extends AsyncNotifier<CartModel> {
  @override
  Future<CartModel> build() async {
    final repo = ref.watch(cartRepositoryProvider);
    return repo.getCart();
  }

  Future<void> refreshCart() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(cartRepositoryProvider);
      return repo.getCart();
    });
  }

  Future<void> addItem({
    required String productId,
    required String variantId,
    int quantity = 1,
  }) async {
    final repo = ref.read(cartRepositoryProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      return repo.addItem(
        productId: productId,
        variantId: variantId,
        quantity: quantity,
      );
    });
  }

  Future<void> updateQuantity({
    required String cartItemId,
    required int quantity,
  }) async {
    final repo = ref.read(cartRepositoryProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      return repo.updateItem(
        cartItemId: cartItemId,
        quantity: quantity,
      );
    });
  }

  Future<void> removeItem(String cartItemId) async {
    final repo = ref.read(cartRepositoryProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      return repo.removeItem(cartItemId);
    });
  }

  Future<void> clearCart() async {
    final repo = ref.read(cartRepositoryProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      return repo.clearCart();
    });
  }
}

final cartNotifierProvider =
    AsyncNotifierProvider<CartNotifier, CartModel>(CartNotifier.new);

final cartItemCountProvider = Provider<int>((ref) {
  final cartAsync = ref.watch(cartNotifierProvider);
  return cartAsync.maybeWhen(
    data: (cart) => cart.totalItems,
    orElse: () => 0,
  );
});

