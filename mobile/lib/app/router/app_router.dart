import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/profile/presentation/screens/active_sessions_screen.dart';
import '../../features/profile/presentation/screens/change_password_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/shop/presentation/screens/json_catalog_screen.dart';
import '../../features/shop/presentation/screens/product_detail_screen.dart';
import '../../features/shop/presentation/screens/shop_home_screen.dart';
import '../../features/shop/presentation/screens/wishlist_screen.dart';
import '../../features/stylist/presentation/screens/saved_outfits_screen.dart';
import '../../features/stylist/presentation/screens/stylist_chat_screen.dart';
import '../../features/stylist/presentation/screens/stylist_screen.dart';
import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/checkout/data/models/order_model.dart';
import '../../features/checkout/presentation/screens/checkout_screen.dart';
import '../../features/checkout/presentation/screens/order_confirmation_screen.dart';
import '../../features/checkout/presentation/screens/order_detail_screen.dart';
import '../../features/checkout/presentation/screens/orders_screen.dart';
import '../../features/payments/presentation/screens/payment_status_screen.dart';
import '../../features/wardrobe/presentation/screens/wardrobe_add_item_screen.dart';
import '../../features/wardrobe/presentation/screens/wardrobe_analytics_screen.dart';
import '../../features/wardrobe/presentation/screens/wardrobe_item_detail_screen.dart';
import '../../features/wardrobe/presentation/screens/wardrobe_screen.dart';
import 'app_shell.dart';

/// Notifies GoRouter whenever the auth state changes.
class _RouterAuthNotifier extends ChangeNotifier {
  _RouterAuthNotifier(this._ref) {
    _ref.listen<AuthState>(
      authControllerProvider,
      (previous, next) => notifyListeners(),
    );
  }

  final Ref _ref;

  String? redirect(BuildContext context, GoRouterState state) {
    final authState = _ref.read(authControllerProvider);
    final location = state.matchedLocation;
    final isGoingToAuth = location.startsWith('/auth');
    final isGoingToSplash = location == '/splash';
    final isGoingToOnboarding = location.startsWith('/onboarding');

    // 1. Initial state — stay on or navigate to splash.
    if (authState is AuthStateInitial) {
      return isGoingToSplash ? null : '/splash';
    }

    // 2. Loading state — keep user on auth or onboarding if they are submitting, otherwise splash.
    if (authState is AuthStateLoading) {
      if (isGoingToAuth || isGoingToOnboarding) {
        return null;
      }
      return isGoingToSplash ? null : '/splash';
    }

    // 2. Unauthenticated or Error state — allow auth and guest-browseable shop routes;
    // send splash to /shop and redirect protected routes to /auth/login.
    if (authState is AuthStateUnauthenticated || authState is AuthStateError) {
      final isGuestShopRoute = location == '/shop' ||
          location.startsWith('/shop/product/') ||
          location == '/shop/json-catalog';
      if (isGoingToAuth || isGuestShopRoute) {
        return null;
      }
      if (isGoingToSplash) {
        return '/shop';
      }
      return '/auth/login';
    }

    // 3. Authenticated state.
    if (authState is AuthStateAuthenticated) {
      // If user still needs onboarding, force onboarding.
      if (authState.needsOnboarding) {
        return isGoingToOnboarding ? null : '/onboarding';
      }

      // If user is onboarded but trying to access auth or splash, send to home.
      // (Do not redirect /onboarding, so users can re-tune their style preferences from Profile).
      if (isGoingToAuth || isGoingToSplash) {
        return '/home';
      }

      return null;
    }

    return null;
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = _RouterAuthNotifier(ref);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: authNotifier,
    redirect: authNotifier.redirect,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/auth/reset-password',
        builder: (context, state) => ResetPasswordScreen(
          initialToken: state.uri.queryParameters['token'],
        ),
      ),
      GoRoute(
        path: '/cart',
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/order-confirmation',
        builder: (context, state) {
          final order =
              state.extra is OrderModel ? state.extra as OrderModel : null;
          return OrderConfirmationScreen(order: order);
        },
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrdersScreen(),
        routes: [
          GoRoute(
            path: ':orderId',
            builder: (context, state) {
              final orderId = state.pathParameters['orderId']!;
              return OrderDetailScreen(orderId: orderId);
            },
            routes: [
              GoRoute(
                path: 'payment',
                builder: (context, state) {
                  final orderId = state.pathParameters['orderId']!;
                  final initialOrder = state.extra is OrderModel
                      ? state.extra as OrderModel
                      : null;
                  return PaymentStatusScreen(
                    orderId: orderId,
                    initialOrder: initialOrder,
                  );
                },
              ),
            ],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wardrobe',
                builder: (context, state) {
                  return const WardrobeScreen();
                },
                routes: [
                  GoRoute(
                    path: 'add',
                    builder: (context, state) {
                      final userId = state.extra is String
                          ? state.extra as String
                          : null;
                      return WardrobeAddItemScreen(userId: userId);
                    },
                  ),
                  GoRoute(
                    path: 'analytics',
                    builder: (context, state) =>
                        const WardrobeAnalyticsScreen(),
                  ),
                  GoRoute(
                    path: ':itemId',
                    builder: (context, state) {
                      final itemId = state.pathParameters['itemId']!;
                      final userId = state.extra is String
                          ? state.extra as String
                          : null;

                      return WardrobeItemDetailScreen(
                        itemId: itemId,
                        userId: userId,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/shop',
                builder: (context, state) => const ShopHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'product/:idOrSlug',
                    builder: (context, state) {
                      final idOrSlug = state.pathParameters['idOrSlug']!;
                      return ProductDetailScreen(idOrSlug: idOrSlug);
                    },
                  ),
                  GoRoute(
                    path: 'wishlist',
                    builder: (context, state) => const WishlistScreen(),
                  ),
                  GoRoute(
                    path: 'json-catalog',
                    builder: (context, state) => const JsonCatalogScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stylist',
                builder: (context, state) => const StylistScreen(),
                routes: [
                  GoRoute(
                    path: 'saved',
                    builder: (context, state) => const SavedOutfitsScreen(),
                  ),
                  GoRoute(
                    path: 'chat',
                    builder: (context, state) => const StylistChatScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) => const EditProfileScreen(),
                  ),
                  GoRoute(
                    path: 'change-password',
                    builder: (context, state) => const ChangePasswordScreen(),
                  ),
                  GoRoute(
                    path: 'sessions',
                    builder: (context, state) => const ActiveSessionsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
