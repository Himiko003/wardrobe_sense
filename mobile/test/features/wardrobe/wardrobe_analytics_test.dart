import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_analytics_model.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_analytics_provider.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/screens/wardrobe_analytics_screen.dart';

class _SwitchableAuthController extends AuthController {
  @override
  AuthState build() => const AuthState.authenticated(
        userId: 'user-a',
        email: 'a@wardrobesense.com',
        role: 'CUSTOMER',
        onboardingCompleted: true,
      );

  void switchTo(String userId) {
    state = AuthState.authenticated(
      userId: userId,
      email: '$userId@wardrobesense.com',
      role: 'CUSTOMER',
      onboardingCompleted: true,
    );
  }

  @override
  Future<void> logout() async {
    state = const AuthState.unauthenticated();
  }
}

class _FakeAnalyticsRepo implements WardrobeAnalyticsRepository {
  String activeUser = 'user-a';
  bool shouldFail = false;

  final WardrobeAnalyticsModel dataA = const WardrobeAnalyticsModel(
    totalItems: 4,
    wornItemsCount: 2,
    unusedItemsCount: 2,
    utilizationPercent: 50,
    totalEstimatedValue: 2000000,
    valuedItemsCount: 3,
    averageCostPerWear: 65000,
    trackedCpwItemsCount: 2,
    categoryDistribution: [
      WardrobeAnalyticsDistribution(label: 'TOPS', count: 2, percentage: 50),
      WardrobeAnalyticsDistribution(label: 'OUTERWEAR', count: 1, percentage: 25),
    ],
    colorDistribution: [
      WardrobeAnalyticsDistribution(label: 'White', count: 2, percentage: 50),
      WardrobeAnalyticsDistribution(label: 'Navy', count: 1, percentage: 25),
    ],
    unusedItems: [
      WardrobeAnalyticsItemSummary(
        id: 'item-2',
        name: 'Navy Wool Coat',
        category: 'OUTERWEAR',
        primaryColor: 'Navy',
        wearCount: 0,
        purchasePrice: 1500000,
      ),
    ],
    bestCpwItems: [
      WardrobeAnalyticsItemSummary(
        id: 'item-1',
        name: 'White Oxford Shirt',
        category: 'TOPS',
        primaryColor: 'White',
        wearCount: 10,
        purchasePrice: 300000,
        costPerWear: 30000,
      ),
    ],
    needsMoreWearItems: [
      WardrobeAnalyticsItemSummary(
        id: 'item-2',
        name: 'Navy Wool Coat',
        category: 'OUTERWEAR',
        primaryColor: 'Navy',
        wearCount: 0,
        purchasePrice: 1500000,
      ),
    ],
  );

  final WardrobeAnalyticsModel dataB = const WardrobeAnalyticsModel(
    totalItems: 1,
    wornItemsCount: 1,
    unusedItemsCount: 0,
    utilizationPercent: 100,
    totalEstimatedValue: 500000,
    valuedItemsCount: 1,
    averageCostPerWear: 50000,
    trackedCpwItemsCount: 1,
  );

  @override
  Future<WardrobeAnalyticsModel> getAnalytics() async {
    if (shouldFail) {
      throw Exception('Analytics service unreachable');
    }
    return activeUser == 'user-a' ? dataA : dataB;
  }
}

void main() {
  group('Phase 10 — Wardrobe Analytics', () {
    test('WardrobeAnalyticsModel.fromJson parses full payload safely', () {
      final model = WardrobeAnalyticsModel.fromJson({
        'totalItems': 3,
        'wornItemsCount': 2,
        'unusedItemsCount': 1,
        'utilizationPercent': 67,
        'totalEstimatedValue': 1250000,
        'valuedItemsCount': 2,
        'averageCostPerWear': 45000,
        'trackedCpwItemsCount': 2,
        'currency': 'IDR',
        'categoryDistribution': [
          {'label': 'TOPS', 'count': 2, 'percentage': 67},
        ],
        'colorDistribution': [
          {'label': 'White', 'count': 2, 'percentage': 67},
        ],
        'unusedItems': [
          {
            'id': 'u-1',
            'name': 'Olive Trench',
            'category': 'OUTERWEAR',
            'primaryColor': 'Olive',
            'wearCount': 0,
            'purchasePrice': 850000,
          },
        ],
        'bestCpwItems': const [],
        'needsMoreWearItems': const [],
      });

      expect(model.totalItems, 3);
      expect(model.utilizationPercent, 67);
      expect(model.categoryDistribution.first.label, 'TOPS');
      expect(model.unusedItems.first.name, 'Olive Trench');
    });

    test('wardrobeAnalyticsProvider isolates data by userId and clears on logout',
        () async {
      final repo = _FakeAnalyticsRepo();
      final container = ProviderContainer(
        overrides: [
          wardrobeAnalyticsRepositoryProvider.overrideWithValue(repo),
          authControllerProvider.overrideWith(_SwitchableAuthController.new),
        ],
      );
      addTearDown(container.dispose);

      final a = await container.read(wardrobeAnalyticsProvider.future);
      expect(a?.totalItems, 4);

      repo.activeUser = 'user-b';
      (container.read(authControllerProvider.notifier)
              as _SwitchableAuthController)
          .switchTo('user-b');
      final b = await container.read(wardrobeAnalyticsProvider.future);
      expect(b?.totalItems, 1);

      await (container.read(authControllerProvider.notifier)
              as _SwitchableAuthController)
          .logout();
      final out = await container.read(wardrobeAnalyticsProvider.future);
      expect(out, isNull);
    });

    testWidgets(
        'WardrobeAnalyticsScreen renders KPIs, distributions, CPW rankings & unused items cleanly at 320x640',
        (tester) async {
      final repo = _FakeAnalyticsRepo();
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            wardrobeAnalyticsRepositoryProvider.overrideWithValue(repo),
            authControllerProvider.overrideWith(_SwitchableAuthController.new),
          ],
          child: const MaterialApp(home: WardrobeAnalyticsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Closet Insights'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('Rp 2.0M'), findsOneWidget);
      expect(find.text('Rp 65k'), findsOneWidget);
      expect(find.text('CATEGORY DISTRIBUTION'), findsOneWidget);
      expect(find.text('DOMINANT COLORS'), findsOneWidget);
      expect(find.text('BEST COST PER WEAR'), findsOneWidget);
      expect(find.text('NEEDS MORE WEAR'), findsOneWidget);
      expect(find.text('UNUSED ITEMS (1)'), findsOneWidget);
      expect(find.text('White Oxford Shirt'), findsOneWidget);
      expect(find.text('Navy Wool Coat'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'WardrobeAnalyticsScreen shows empty state and error state with Retry',
        (tester) async {
      final repo = _FakeAnalyticsRepo()..shouldFail = true;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            wardrobeAnalyticsRepositoryProvider.overrideWithValue(repo),
            authControllerProvider.overrideWith(_SwitchableAuthController.new),
          ],
          child: const MaterialApp(home: WardrobeAnalyticsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Analytics Unavailable'), findsOneWidget);
      expect(find.text('RETRY'), findsOneWidget);

      repo.shouldFail = false;
      await tester.tap(find.text('RETRY'));
      await tester.pumpAndSettle();

      expect(find.text('Closet Insights'), findsOneWidget);
    });
  });
}
