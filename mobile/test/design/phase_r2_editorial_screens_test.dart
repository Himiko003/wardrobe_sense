import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wardrobe_sense/app/theme/app_theme.dart';
import 'package:wardrobe_sense/design/design.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/home/presentation/screens/home_screen.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_variant_model.dart';
import 'package:wardrobe_sense/features/shop/presentation/providers/shop_providers.dart';
import 'package:wardrobe_sense/features/shop/presentation/screens/product_detail_screen.dart';
import 'package:wardrobe_sense/features/shop/presentation/screens/shop_home_screen.dart';
import 'package:wardrobe_sense/features/shop/presentation/widgets/product_variant_selector.dart';
import 'package:wardrobe_sense/features/stylist/data/models/wardrobe_gap_report_model.dart';
import 'package:wardrobe_sense/features/stylist/data/repositories/stylist_repository.dart';
import 'package:wardrobe_sense/features/stylist/presentation/providers/stylist_providers.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_page_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_dependencies.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/screens/wardrobe_item_detail_screen.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/screens/wardrobe_screen.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/widgets/wardrobe_item_details_panel.dart';

import '../features/shop/shop_test_fixtures.dart';

class _MockWardrobeRepository extends Mock implements WardrobeRepository {}

class _MockStylistRepository extends Mock implements StylistRepository {}

class _FakeAuthNotifier extends AuthController {
  @override
  AuthState build() => const AuthStateAuthenticated(
        userId: 'user-1',
        email: 'tester@wardrobesense.com',
        role: 'CUSTOMER',
        onboardingCompleted: true,
        displayName: 'Alex Morgan',
      );
}

WardrobeItemModel _wardrobeItem({
  required String id,
  required String name,
  WardrobeCategory category = WardrobeCategory.tops,
  int wearCount = 0,
  String? purchasePrice,
}) {
  final now = DateTime.utc(2026, 12, 6);
  return WardrobeItemModel(
    id: id,
    userId: 'user-1',
    name: name,
    category: category,
    primaryColor: 'Olive',
    pattern: WardrobePattern.solid,
    style: WardrobeStyle.casual,
    wearCount: wearCount,
    purchasePrice: purchasePrice,
    currency: 'IDR',
    status: WardrobeItemStatus.active,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Phase R2 — Home Screen Honesty & Responsive Layout', () {
    testWidgets(
      'omits fake fallback metrics and dead notification bell, uses real data and avoids 320px overflow',
      (tester) async {
        final wardrobeRepo = _MockWardrobeRepository();
        final stylistRepo = _MockStylistRepository();
        when(() => stylistRepo.getWardrobeGaps()).thenAnswer(
          (_) async => const WardrobeGapReportModel(
            summary: 'Balanced core layers with two daily pieces ready.',
            totalItems: 2,
            stats: WardrobeGapStatsModel(),
          ),
        );
        when(() => stylistRepo.getSavedOutfits())
            .thenAnswer((_) async => const []);
        when(
          () => wardrobeRepo.getItems(
            userId: 'user-1',
            q: null,
            category: null,
            status: null,
            isFavorite: null,
            page: 1,
            limit: 20,
            sortBy: 'createdAt',
            sortOrder: 'desc',
          ),
        ).thenAnswer(
          (_) async => WardrobePageModel(
            items: [
              _wardrobeItem(
                id: 'w1',
                name: 'Sage Cotton Overshirt',
                wearCount: 2,
                purchasePrice: '100000',
              ),
              _wardrobeItem(
                id: 'w2',
                name: 'Linen Wide Trousers',
                category: WardrobeCategory.bottoms,
                wearCount: 0,
              ),
            ],
            page: 1,
            limit: 20,
            total: 2,
            totalPages: 1,
          ),
        );

        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_FakeAuthNotifier.new),
              wardrobeRepositoryProvider.overrideWithValue(wardrobeRepo),
              stylistRepositoryProvider.overrideWithValue(stylistRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.25),
                ),
                child: child!,
              ),
              home: const HomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.notifications_none_outlined), findsNothing);
        expect(find.text('28°C • CASUAL CAMPUS'), findsNothing);
        expect(find.text('Rp 48k'), findsNothing);
        expect(find.text('78%'), findsNothing);
        expect(find.text('65%'), findsNothing);
        expect(find.text('94% MATCH'), findsNothing);

        // Scroll down to HomeWardrobeSummary on 320x640 (1.25x text scale)
        await tester.scrollUntilVisible(find.text('50%'), 200);
        await tester.pumpAndSettle();

        // Real computed metrics: 1 of 2 worn = 50%, 100000 / 2 = Rp 50k
        expect(find.text('50%'), findsOneWidget);
        expect(find.text('1 of 2 worn'), findsOneWidget);
        expect(find.text('Rp 50k'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Phase R2 — Wardrobe & Shop Responsive Grids + Focus', () {
    testWidgets(
      'WardrobeScreen adapts from 2 cols (390px) -> 3 cols (768px) -> 4 cols (1280px)',
      (tester) async {
        final repo = _MockWardrobeRepository();
        when(
          () => repo.getItems(
            userId: 'user-1',
            q: null,
            category: null,
            status: null,
            isFavorite: null,
            page: 1,
            limit: 20,
            sortBy: 'createdAt',
            sortOrder: 'desc',
          ),
        ).thenAnswer(
          (_) async => WardrobePageModel(
            items: List.generate(
              4,
              (i) => _wardrobeItem(id: 'w$i', name: 'Archive Piece $i'),
            ),
            page: 1,
            limit: 20,
            total: 4,
            totalPages: 1,
          ),
        );

        Future<int> checkColumnsAt(Size size) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                wardrobeRepositoryProvider.overrideWithValue(repo),
              ],
              child: MaterialApp(
                theme: AppTheme.light,
                home: const WardrobeScreen(userId: 'user-1'),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final grid = tester.widget<GridView>(find.byType(GridView));
          final delegate =
              grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
          return delegate.crossAxisCount;
        }

        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        expect(await checkColumnsAt(const Size(390, 844)), 2);
        expect(await checkColumnsAt(const Size(768, 1024)), 3);
        expect(await checkColumnsAt(const Size(1280, 800)), 4);
      },
    );

    testWidgets(
      'ShopHomeScreen removes marquee/dev icon, uses canonical ProductCardView across 4 cols on 1280px, and supports Tab traversal',
      (tester) async {
        final fakeRepo = FakeCatalogRepository();
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              catalogRepositoryProvider.overrideWithValue(fakeRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const ShopHomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(Marquee), findsNothing);
        expect(find.byIcon(Icons.dataset_outlined), findsNothing);
        expect(find.text('VOL. 04'), findsNothing);
        expect(find.byType(ProductCardView), findsWidgets);

        final grid = tester.widget<GridView>(find.byType(GridView));
        final delegate =
            grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(delegate.crossAxisCount, 4);

        final searchField = find.byType(TextField);
        await tester.tap(searchField);
        await tester.pump();
        for (var i = 0; i < 6; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        expect(FocusManager.instance.primaryFocus, isNotNull);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Phase R2 — Product Detail Variant Sorting & Desktop Split', () {
    test('sortProductVariants orders waist & apparel sizes naturally', () {
      const variants = [
        ProductVariantModel(
          id: 'v1',
          productId: 'p1',
          sku: 'S32',
          size: '32',
          inventoryQuantity: 4,
        ),
        ProductVariantModel(
          id: 'v2',
          productId: 'p1',
          sku: 'S34',
          size: '34',
          inventoryQuantity: 4,
        ),
        ProductVariantModel(
          id: 'v3',
          productId: 'p1',
          sku: 'S30',
          size: '30',
          inventoryQuantity: 4,
        ),
        ProductVariantModel(
          id: 'v4',
          productId: 'p1',
          sku: 'S28',
          size: '28',
          inventoryQuantity: 4,
        ),
      ];

      final sorted = sortProductVariants(variants);
      expect(sorted.map((v) => v.size).toList(), ['28', '30', '32', '34']);

      expect(compareSizeLabels('S', 'M') < 0, isTrue);
      expect(compareSizeLabels('M', 'L') < 0, isTrue);
      expect(compareSizeLabels('XS', 'XL') < 0, isTrue);
    });

    testWidgets(
      'ProductDetailScreen sorts unsorted waist sizes, formats enum specs, and uses 2-column desktop layout',
      (tester) async {
        final customProduct = ProductModel(
          id: kTestProduct1.id,
          name: 'Beige Relaxed Wide Chinos',
          slug: 'beige-relaxed-wide-chinos',
          description: 'Structured cotton twill trousers.',
          wardrobeCategory: 'BOTTOMS',
          primaryColor: 'Beige',
          price: 529000,
          currency: 'IDR',
          rating: 4.7,
          seasons: const ['ALL_SEASON'],
          occasions: const ['SMART_CASUAL'],
          variants: const [
            ProductVariantModel(
              id: 'var-32',
              productId: 'prod-1',
              sku: 'C-32',
              size: '32',
              color: 'Khaki Beige',
              inventoryQuantity: 2,
            ),
            ProductVariantModel(
              id: 'var-34',
              productId: 'prod-1',
              sku: 'C-34',
              size: '34',
              color: 'Khaki Beige',
              inventoryQuantity: 5,
            ),
            ProductVariantModel(
              id: 'var-28',
              productId: 'prod-1',
              sku: 'C-28',
              size: '28',
              color: 'Khaki Beige',
              inventoryQuantity: 5,
            ),
          ],
          brand: kTestBrand,
        );

        final customRepo = _CustomProductCatalogRepository(customProduct);

        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              catalogRepositoryProvider.overrideWithValue(customRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: ProductDetailScreen(idOrSlug: customProduct.id),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final x28 = tester.getTopLeft(find.text('28')).dx;
        final x32 = tester.getTopLeft(find.text('32')).dx;
        final x34 = tester.getTopLeft(find.text('34')).dx;
        expect(x28, lessThan(x32));
        expect(x32, lessThan(x34));

        await tester.tap(find.text('32'));
        await tester.pumpAndSettle();
        expect(find.text('Only 2 left in stock'), findsOneWidget);
        expect(find.textContaining('—'), findsNothing);

        expect(find.text('All Season'), findsOneWidget);
        expect(find.text('Smart Casual'), findsOneWidget);

        expect(find.text('Add to Bag'), findsOneWidget);
      },
    );
  });

  group('Phase R2 — Wardrobe Item Detail Modularity & Contrast', () {
    testWidgets(
      'WardrobeWearActionCard uses Ivory/Sage ink over Deep Olive without dark-on-dark failure',
      (tester) async {
        final repo = _MockWardrobeRepository();
        final item = _wardrobeItem(
          id: 'item-9',
          name: 'Washed Indigo Denim Trucker Jacket',
          category: WardrobeCategory.outerwear,
          wearCount: 3,
        );
        when(() => repo.getItem(userId: 'user-1', itemId: 'item-9'))
            .thenAnswer((_) async => item);

        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              wardrobeRepositoryProvider.overrideWithValue(repo),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const WardrobeItemDetailScreen(
                itemId: 'item-9',
                userId: 'user-1',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(WardrobeWearActionCard), findsOneWidget);
        final rotationText =
            tester.widget<Text>(find.text('ACTIVE ROTATION'));
        expect(rotationText.style?.color, AppColors.sageSurfaceTint);
        expect(find.text('Mark this piece as worn'), findsOneWidget);
        expect(find.text('Specifications'), findsOneWidget);

        // Verify mobile overlay back button is pinned at top (< 80px), not bottom of hero
        tester.view.physicalSize = const Size(390, 844);
        await tester.pumpAndSettle();
        final backTop = tester.getTopLeft(find.byType(EditorialBackButton)).dy;
        final actionsTop = tester.getTopLeft(find.byTooltip('Item actions')).dy;
        expect(backTop, lessThan(40));
        expect(actionsTop, lessThan(40));
      },
    );
  });
}

class _CustomProductCatalogRepository extends FakeCatalogRepository {
  _CustomProductCatalogRepository(this._single);

  final ProductModel _single;

  @override
  Future<ProductModel> getProductByIdOrSlug(String idOrSlug) async => _single;
}
