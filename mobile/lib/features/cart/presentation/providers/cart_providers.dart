import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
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
  static const CartModel _emptyCart = CartModel(items: [], currency: 'IDR');
  int _authGeneration = 0;

  @override
  Future<CartModel> build() async {
    final gen = ++_authGeneration;
    final authUserId =
        ref.watch(authControllerProvider.select((s) => s.userId));
    if (authUserId == null) {
      return _emptyCart;
    }
    final repo = ref.watch(cartRepositoryProvider);
    final cart = await repo.getCart();
    if (!ref.mounted ||
        _authGeneration != gen ||
        ref.read(authControllerProvider).userId != authUserId) {
      return _emptyCart;
    }
    return cart;
  }

  Future<void> refreshCart({bool rethrowOnError = false}) async {
    final requestGen = _authGeneration;
    final requestUserId = ref.read(authControllerProvider).userId;
    if (requestUserId == null) {
      if (ref.mounted) {
        state = const AsyncData(_emptyCart);
      }
      return;
    }
    final previous = state;
    if (!previous.hasValue) {
      state = const AsyncValue.loading();
    }
    try {
      final repo = ref.read(cartRepositoryProvider);
      final cart = await repo.getCart();
      if (!ref.mounted ||
          _authGeneration != requestGen ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      state = AsyncData(cart);
    } catch (e, st) {
      if (!ref.mounted ||
          _authGeneration != requestGen ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      state = previous.hasValue ? previous : AsyncError(e, st);
      if (rethrowOnError) {
        rethrow;
      }
    }
  }

  Future<void> addItem({
    required String productId,
    required String variantId,
    int quantity = 1,
  }) async {
    final requestGen = _authGeneration;
    final requestUserId = ref.read(authControllerProvider).userId;
    if (requestUserId == null) {
      throw StateError('Authentication required.');
    }
    final previous = state;
    final repo = ref.read(cartRepositoryProvider);
    try {
      final updated = await repo.addItem(
        productId: productId,
        variantId: variantId,
        quantity: quantity,
      );
      if (!ref.mounted ||
          _authGeneration != requestGen ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      state = AsyncData(updated);
    } catch (e, st) {
      if (!ref.mounted ||
          _authGeneration != requestGen ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      state = previous.hasValue ? previous : AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> updateQuantity({
    required String cartItemId,
    required int quantity,
  }) async {
    final requestUserId = ref.read(authControllerProvider).userId;
    if (requestUserId == null) {
      throw StateError('Authentication required.');
    }
    final previous = state;
    final repo = ref.read(cartRepositoryProvider);
    try {
      final updated = await repo.updateItem(
        cartItemId: cartItemId,
        quantity: quantity,
      );
      if (!ref.mounted ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      state = AsyncData(updated);
    } catch (e, st) {
      if (!ref.mounted ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      state = previous.hasValue ? previous : AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> removeItem(String cartItemId) async {
    final requestUserId = ref.read(authControllerProvider).userId;
    if (requestUserId == null) {
      throw StateError('Authentication required.');
    }
    final previous = state;
    final repo = ref.read(cartRepositoryProvider);
    try {
      final updated = await repo.removeItem(cartItemId);
      if (!ref.mounted ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      state = AsyncData(updated);
    } catch (e, st) {
      if (!ref.mounted ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      state = previous.hasValue ? previous : AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> clearCart() async {
    final requestUserId = ref.read(authControllerProvider).userId;
    if (requestUserId == null) {
      throw StateError('Authentication required.');
    }
    final previous = state;
    final repo = ref.read(cartRepositoryProvider);
    try {
      final updated = await repo.clearCart();
      if (!ref.mounted ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      state = AsyncData(updated);
    } catch (e, st) {
      if (!ref.mounted ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      state = previous.hasValue ? previous : AsyncError(e, st);
      rethrow;
    }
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

