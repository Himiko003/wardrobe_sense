import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/app/router/app_router.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/stylist/data/models/outfit_recommendation_model.dart';
import 'package:wardrobe_sense/features/stylist/data/repositories/stylist_repository.dart';
import 'package:wardrobe_sense/features/stylist/presentation/providers/stylist_providers.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_page_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_providers.dart';

class _SwitchAuthCtrl extends AuthController {
  @override
  AuthState build() => const AuthState.unauthenticated();

  void signIn() {
    state = const AuthState.authenticated(
      userId: 'u1',
      email: 'u1@example.com',
      role: 'CUSTOMER',
      onboardingCompleted: true,
    );
  }
}

class _EmptyStylistRepo implements StylistRepository {
  @override
  Future<List<OutfitRecommendationModel>> generateOutfits({
    String? occasion,
    String? style,
    double? temperatureC,
    String? condition,
    String? timeOfDay,
    int? targetFormality,
    String? anchorItemId,
    List<String>? excludeSignatures,
    int limit = 3,
  }) async =>
      const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => Future.value(null);
}

class _EmptyWardrobeRepo implements WardrobeRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future.value(
        const WardrobePageModel(
          items: [],
          total: 0,
          page: 1,
          limit: 20,
          totalPages: 1,
        ),
      );
}

void main() {
  testWidgets(
    'AppShell does not trigger _dependents.isEmpty when switching desktop <-> mobile on /stylist',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(_SwitchAuthCtrl.new),
          stylistRepositoryProvider.overrideWithValue(_EmptyStylistRepo()),
          wardrobeRepositoryProvider.overrideWithValue(_EmptyWardrobeRepo()),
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

      // Start as guest on /shop, then sign in and open /stylist
      expect(router.routeInformationProvider.value.uri.path, '/shop');
      (container.read(authControllerProvider.notifier) as _SwitchAuthCtrl)
          .signIn();
      await tester.pumpAndSettle();

      router.go('/stylist');
      await tester.pumpAndSettle();

      // Switch viewport from desktop (>=900) to mobile (<900)
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpAndSettle();

      // Switch back to desktop, then mobile again
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      await tester.pumpAndSettle();
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpAndSettle();

      // Also navigate into sub-route /stylist/chat and back to /stylist
      router.push('/stylist/chat');
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
    },
  );
}
