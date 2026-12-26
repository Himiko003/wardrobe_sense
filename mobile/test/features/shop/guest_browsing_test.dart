import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wardrobe_sense/app/router/app_router.dart';
import 'package:wardrobe_sense/design/widgets/floating_nav_bar.dart';
import 'package:wardrobe_sense/features/shop/presentation/screens/shop_home_screen.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/auth/presentation/screens/login_screen.dart';
import 'package:wardrobe_sense/features/cart/data/models/cart_model.dart';
import 'package:wardrobe_sense/features/cart/data/repositories/cart_repository.dart';
import 'package:wardrobe_sense/features/cart/presentation/providers/cart_providers.dart';
import 'package:wardrobe_sense/features/shop/presentation/providers/shop_providers.dart';
import 'package:wardrobe_sense/features/shop/presentation/screens/product_detail_screen.dart';
import 'package:wardrobe_sense/features/shop/presentation/widgets/product_card.dart';

import 'shop_test_fixtures.dart';

class _GuestAuthController extends AuthController {
  @override
  AuthState build() => const AuthState.unauthenticated();
}

class _TrackingCartRepo implements CartRepository {
  int addItemCalls = 0;

  @override
  Future<CartModel> getCart() async => const CartModel(items: []);

  @override
  Future<CartModel> addItem({
    required String productId,
    required String variantId,
    int quantity = 1,
  }) async {
    addItemCalls += 1;
    return const CartModel(items: []);
  }

  @override
  Future<CartModel> updateItem({
    required String cartItemId,
    required int quantity,
  }) async =>
      const CartModel(items: []);

  @override
  Future<CartModel> removeItem(String cartItemId) async =>
      const CartModel(items: []);

  @override
  Future<CartModel> clearCart() async => const CartModel(items: []);

  @override
  Future<Map<String, dynamic>> validateCart() async => {'isValid': true};
}

void main() {
  group('Guest Browsing & Auth Gate', () {
    late FakeCatalogRepository fakeCatalogRepo;
    late _TrackingCartRepo trackingCartRepo;

    setUp(() {
      fakeCatalogRepo = FakeCatalogRepository();
      trackingCartRepo = _TrackingCartRepo();
    });

    testWidgets(
      'appRouter redirects unauthenticated splash to /shop and gates protected routes to /auth/login',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            authControllerProvider.overrideWith(_GuestAuthController.new),
            catalogRepositoryProvider.overrideWithValue(fakeCatalogRepo),
            cartRepositoryProvider.overrideWithValue(trackingCartRepo),
          ],
        );
        addTearDown(container.dispose);

        final router = container.read(appRouterProvider);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        expect(router.routeInformationProvider.value.uri.path, '/shop');
        expect(find.text('Shop'), findsOneWidget);
        expect(find.text('Profile'), findsOneWidget);
        expect(find.text('Home'), findsNothing);
        expect(find.text('Wardrobe'), findsNothing);
        expect(find.text('Stylist'), findsNothing);

        router.go('/shop/product/${kTestProduct1.slug}');
        await tester.pumpAndSettle();
        expect(
          router.routeInformationProvider.value.uri.path,
          '/shop/product/${kTestProduct1.slug}',
        );

        for (final protectedPath in const [
          '/shop/wishlist',
          '/cart',
          '/checkout',
          '/home',
          '/wardrobe',
          '/stylist',
          '/profile',
        ]) {
          router.go(protectedPath);
          await tester.pumpAndSettle();
          expect(
            router.routeInformationProvider.value.uri.path,
            '/auth/login',
            reason: '$protectedPath must redirect guest to /auth/login',
          );
        }
      },
    );

    testWidgets(
      'ProductDetailScreen allows guest viewing, hides compatibility error, and routes Add to Bag + Wishlist to /auth/login',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/shop/product/${kTestProduct1.slug}',
          routes: [
            GoRoute(
              path: '/shop/product/:idOrSlug',
              builder: (_, state) => ProductDetailScreen(
                idOrSlug: state.pathParameters['idOrSlug']!,
              ),
            ),
            GoRoute(
              path: '/auth/login',
              builder: (_, _) => const LoginScreen(),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_GuestAuthController.new),
              catalogRepositoryProvider.overrideWithValue(fakeCatalogRepo),
              cartRepositoryProvider.overrideWithValue(trackingCartRepo),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(kTestProduct1.name), findsOneWidget);
        expect(
          find.text('Sign in to see how this piece pairs with your wardrobe.'),
          findsOneWidget,
        );

        // Tap Add to Bag as guest -> should NOT call addItem, should push /auth/login
        await tester.tap(find.text('Add to Bag').first);
        await tester.pumpAndSettle();

        expect(trackingCartRepo.addItemCalls, 0);
        expect(find.byType(LoginScreen), findsOneWidget);

        // Back button on LoginScreen returns to product detail
        await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
        await tester.pumpAndSettle();
        expect(find.byType(ProductDetailScreen), findsOneWidget);

        // Tap Wishlist heart as guest -> pushes /auth/login
        await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
        await tester.pumpAndSettle();
        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );

    testWidgets(
      'ProductCard wishlist tap as guest prompts login without mutating wishlist',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/shop',
          routes: [
            GoRoute(
              path: '/shop',
              builder: (_, _) => Scaffold(
                body: SizedBox(
                  width: 240,
                  height: 430,
                  child: ProductCard(product: kTestProduct1),
                ),
              ),
            ),
            GoRoute(
              path: '/auth/login',
              builder: (_, _) => const Scaffold(body: Text('LOGIN_GATE')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_GuestAuthController.new),
              catalogRepositoryProvider.overrideWithValue(fakeCatalogRepo),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
        await tester.pumpAndSettle();

        expect(find.text('LOGIN_GATE'), findsOneWidget);
      },
    );

    testWidgets(
      'LoginScreen back button navigates to /shop when opened directly without back stack',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/auth/login',
          routes: [
            GoRoute(
              path: '/auth/login',
              builder: (_, _) => const LoginScreen(),
            ),
            GoRoute(
              path: '/shop',
              builder: (_, _) => const Scaffold(body: Text('SHOP_HOME')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_GuestAuthController.new),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
        await tester.pumpAndSettle();

        expect(find.text('SHOP_HOME'), findsOneWidget);
      },
    );

    testWidgets(
      'FloatingNavBar ignores taps on disabled tabs (Home, Wardrobe, Stylist) while keeping Shop and Profile active',
      (tester) async {
        final selectedIndices = <int>[];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              bottomNavigationBar: FloatingNavBar(
                currentIndex: 2,
                onSelected: selectedIndices.add,
                items: const [
                  FloatingNavItem(
                    label: 'Home',
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home_rounded,
                    enabled: false,
                  ),
                  FloatingNavItem(
                    label: 'Wardrobe',
                    icon: Icons.checkroom_outlined,
                    selectedIcon: Icons.checkroom_rounded,
                    enabled: false,
                  ),
                  FloatingNavItem(
                    label: 'Shop',
                    icon: Icons.shopping_bag_outlined,
                    selectedIcon: Icons.shopping_bag_rounded,
                  ),
                  FloatingNavItem(
                    label: 'Stylist',
                    icon: Icons.style_outlined,
                    selectedIcon: Icons.style_rounded,
                    enabled: false,
                  ),
                  FloatingNavItem(
                    label: 'Profile',
                    icon: Icons.person_outline_rounded,
                    selectedIcon: Icons.person_rounded,
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('Home'));
        await tester.tap(find.text('Wardrobe'));
        await tester.tap(find.text('Stylist'));
        expect(selectedIndices, isEmpty);

        await tester.tap(find.text('Shop'));
        await tester.tap(find.text('Profile'));
        expect(selectedIndices, [2, 4]);
      },
    );

    testWidgets(
      'ShopHomeScreen displays editorial hero section and header Sign In icon routes guests to /auth/login',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/shop',
          routes: [
            GoRoute(
              path: '/shop',
              builder: (_, _) => const ShopHomeScreen(),
            ),
            GoRoute(
              path: '/auth/login',
              builder: (_, _) => const Scaffold(body: Text('LOGIN_GATE')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_GuestAuthController.new),
              catalogRepositoryProvider.overrideWithValue(fakeCatalogRepo),
              cartRepositoryProvider.overrideWithValue(trackingCartRepo),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('The New Essentials'), findsOneWidget);
        expect(find.text('SHOP NOW'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('shop_account_button')));
        await tester.pumpAndSettle();

        expect(find.text('LOGIN_GATE'), findsOneWidget);
      },
    );
  });
}
