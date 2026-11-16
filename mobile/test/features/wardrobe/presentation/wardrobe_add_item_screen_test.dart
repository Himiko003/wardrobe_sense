import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/create_wardrobe_item_request.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_dependencies.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/screens/wardrobe_add_item_screen.dart';

class MockWardrobeRepository extends Mock implements WardrobeRepository {}

class FakeCreateWardrobeItemRequest extends Fake
    implements CreateWardrobeItemRequest {}

class FakeWardrobeItemModel extends Fake implements WardrobeItemModel {}

WardrobeItemModel _sampleItem({
  String id = 'item-new',
  String name = 'Heavyweight Boxy T-Shirt',
}) {
  final now = DateTime.utc(2026, 1, 1);
  return WardrobeItemModel(
    id: id,
    userId: 'user-123',
    name: name,
    category: WardrobeCategory.tops,
    subcategory: 'T-Shirt',
    primaryColor: 'Black',
    pattern: WardrobePattern.solid,
    material: 'Cotton',
    style: WardrobeStyle.casual,
    formality: 2,
    seasons: const [WardrobeSeason.allSeason],
    occasions: const [WardrobeOccasion.casual],
    currency: 'IDR',
    status: WardrobeItemStatus.active,
    createdAt: now,
    updatedAt: now,
  );
}

class _FakeAuthenticatedAuthController extends AuthController {
  _FakeAuthenticatedAuthController(this._userId);
  final String _userId;

  @override
  AuthState build() {
    return AuthState.authenticated(
      userId: _userId,
      email: 'user@example.com',
      role: 'CUSTOMER',
      onboardingCompleted: true,
      displayName: 'Test User',
    );
  }
}

Widget _testApp({
  required MockWardrobeRepository repository,
  String userId = 'user-123',
}) {
  return ProviderScope(
    overrides: [
      wardrobeRepositoryProvider.overrideWithValue(repository),
      authControllerProvider.overrideWith(
        () => _FakeAuthenticatedAuthController(userId),
      ),
    ],
    child: MaterialApp(
      home: WardrobeAddItemScreen(userId: userId),
    ),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeCreateWardrobeItemRequest());
    registerFallbackValue(FakeWardrobeItemModel());
  });

  late MockWardrobeRepository repository;

  setUp(() {
    repository = MockWardrobeRepository();
  });

  testWidgets('renders add garment screen with form fields and default values',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _testApp(repository: repository),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add Garment'), findsOneWidget);
    expect(find.text('Add Garment Photo'), findsOneWidget);
    expect(find.text('Basic Information'), findsOneWidget);
    expect(find.text('Garment Name *'), findsOneWidget);
    expect(find.text('Style & Occasion Context'), findsOneWidget);
    expect(find.text('Add to Wardrobe'), findsOneWidget);
  });

  testWidgets('empty garment name prevents submission with validation error',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _testApp(repository: repository),
    );
    await tester.pumpAndSettle();

    final submitFinder = find.text('Add to Wardrobe');
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();

    expect(find.text('Name is required'), findsOneWidget);
    verifyNever(() => repository.createItem(any()));
  });

  testWidgets('filling required name and submitting creates item via repository',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final createdItem = _sampleItem();

    when(() => repository.createItem(any()))
        .thenAnswer((_) async => createdItem);

    await tester.pumpWidget(
      _testApp(repository: repository),
    );
    await tester.pumpAndSettle();

    // Enter name
    final nameField = find.widgetWithText(TextFormField, 'Garment Name *');
    await tester.enterText(nameField, 'Vintage Oversized Tee');
    await tester.pumpAndSettle();

    final submitFinder = find.text('Add to Wardrobe');
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();

    verify(
      () => repository.createItem(
        any(
          that: isA<CreateWardrobeItemRequest>().having(
            (r) => r.name,
            'name',
            'Vintage Oversized Tee',
          ).having(
            (r) => r.category,
            'category',
            WardrobeCategory.tops,
          ).having(
            (r) => r.primaryColor,
            'primaryColor',
            'Black',
          ),
        ),
      ),
    ).called(1);
  });

  testWidgets('selecting subcategory chip populates subcategory and name',
      (tester) async {
    await tester.pumpWidget(
      _testApp(repository: repository),
    );
    await tester.pumpAndSettle();

    // Tap 'Hoodie' subcategory chip
    final hoodieChip = find.widgetWithText(ActionChip, 'Hoodie');
    expect(hoodieChip, findsOneWidget);
    await tester.tap(hoodieChip);
    await tester.pumpAndSettle();

    // Name field should now be pre-filled with 'Black Hoodie'
    expect(find.text('Black Hoodie'), findsOneWidget);
  });
}
