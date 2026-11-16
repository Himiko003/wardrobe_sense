import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wardrobe_sense/app/app.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';

class _FakeAuthenticatedAuthController extends AuthController {
  @override
  AuthState build() {
    return const AuthState.authenticated(
      userId: 'test-user-id',
      email: 'test@example.com',
      role: 'CUSTOMER',
      onboardingCompleted: true,
      displayName: 'Test User',
    );
  }
}

class _FakeUnauthenticatedAuthController extends AuthController {
  @override
  AuthState build() {
    return const AuthState.unauthenticated();
  }
}

void main() {
  testWidgets('Wardrobe Sense application boots to login when unauthenticated',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider
              .overrideWith(_FakeUnauthenticatedAuthController.new),
        ],
        child: const WardrobeSenseApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets(
      'Wardrobe Sense application boots to main shell when authenticated and onboarded',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider
              .overrideWith(_FakeAuthenticatedAuthController.new),
        ],
        child: const WardrobeSenseApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Wardrobe'), findsWidgets);
    expect(find.text('Shop'), findsWidgets);
    expect(find.text('Stylist'), findsWidgets);
    expect(find.text('Profile'), findsWidgets);
  });
}
