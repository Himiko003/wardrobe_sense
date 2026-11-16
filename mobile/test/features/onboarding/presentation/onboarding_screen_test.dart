import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:wardrobe_sense/features/onboarding/presentation/widgets/curator_id_card.dart';
import 'package:wardrobe_sense/features/onboarding/presentation/widgets/onboarding_stepper_bar.dart';

class _FakeAuthenticatedNeedsOnboardingController extends AuthController {
  @override
  AuthState build() {
    return const AuthState.authenticated(
      userId: 'test-user-id',
      email: 'test@example.com',
      role: 'CUSTOMER',
      onboardingCompleted: false,
      displayName: null,
    );
  }
}

void main() {
  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          _FakeAuthenticatedNeedsOnboardingController.new,
        ),
      ],
      child: const MaterialApp(
        home: OnboardingScreen(),
      ),
    );
  }

  testWidgets('renders step 1 with manifesto and stepper bar', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingStepperBar), findsOneWidget);
    expect(find.text('PHASE 01 / 05'), findsOneWidget);
    expect(find.text('MANIFESTO'), findsOneWidget);
    expect(find.text('Understand what you own before you buy.'), findsOneWidget);
    expect(find.text('CONTINUE'), findsOneWidget);
  });

  testWidgets('advances to step 2 on Continue tap', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();

    expect(find.text('PHASE 02 / 05'), findsOneWidget);
    expect(find.text('AESTHETIC'), findsOneWidget);
    expect(find.text('Your Aesthetic'), findsOneWidget);
    expect(find.text('Minimal'), findsOneWidget);
    expect(find.text('Streetwear'), findsOneWidget);
  });

  testWidgets('skip button jumps directly to step 5 curator pass', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    final skipButton = find.text('Skip');
    expect(skipButton, findsOneWidget);

    await tester.tap(skipButton);
    await tester.pumpAndSettle();

    expect(find.text('PHASE 05 / 05'), findsOneWidget);
    expect(find.text('IDENTITY'), findsOneWidget);
    expect(find.text('Claim Your Archive'), findsOneWidget);
    expect(find.byType(CuratorIdCard), findsOneWidget);
    expect(find.text('INITIALIZE WARDROBE'), findsOneWidget);
  });

  testWidgets('typing display name updates curator pass live', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    final textField = find.byType(TextField);
    expect(textField, findsOneWidget);

    await tester.enterText(textField, 'Cristian Dior');
    await tester.pumpAndSettle();

    expect(find.text('CRISTIAN DIOR'), findsOneWidget);
  });
}

