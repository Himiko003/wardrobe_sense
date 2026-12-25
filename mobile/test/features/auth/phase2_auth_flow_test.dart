import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:wardrobe_sense/shared/widgets/buttons/primary_button.dart';
import 'package:wardrobe_sense/features/auth/data/models/auth_response.dart';
import 'package:wardrobe_sense/features/auth/data/models/auth_user.dart';
import 'package:wardrobe_sense/features/auth/data/models/session_info.dart';
import 'package:wardrobe_sense/features/auth/data/models/user_preferences.dart';
import 'package:wardrobe_sense/features/auth/data/models/user_profile.dart';
import 'package:wardrobe_sense/features/auth/data/repositories/auth_repository.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:wardrobe_sense/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:wardrobe_sense/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:wardrobe_sense/features/profile/presentation/screens/active_sessions_screen.dart';
import 'package:wardrobe_sense/features/profile/presentation/screens/change_password_screen.dart';

class _FakeAuthRepository implements AuthRepository {
  String? lastForgotEmail;
  String? lastResetToken;
  String? lastResetPassword;
  String? lastCurrentPassword;
  String? lastNewPassword;
  bool revokedOthers = false;
  bool updatedPreferences = false;
  bool completedOnboarding = false;
  bool failUpdatePreferences = false;
  bool loggedOut = false;
  bool clearedSession = false;

  @override
  Future<void> logout() async {
    loggedOut = true;
  }

  @override
  Future<void> clearSession() async {
    clearedSession = true;
  }

  @override
  Future<String> forgotPassword(String email) async {
    lastForgotEmail = email;
    return 'If an account with that email exists, password reset instructions have been sent.';
  }

  @override
  Future<String> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    lastResetToken = token;
    lastResetPassword = newPassword;
    return 'Password has been reset.';
  }

  @override
  Future<AuthResponse> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    lastCurrentPassword = currentPassword;
    lastNewPassword = newPassword;
    return AuthResponse(
      accessToken: 'new-access',
      refreshToken: 'new-refresh',
      accessTokenExpiresIn: 900,
      refreshTokenExpiresAt: '2027-01-12T00:00:00.000Z',
      user: const AuthUser(
        id: 'user-1',
        email: 'user@example.com',
        role: 'CUSTOMER',
      ),
    );
  }

  @override
  Future<List<SessionInfo>> listSessions() async {
    return [
      SessionInfo(
        id: 'sess-current',
        userAgent: 'Pixel 7',
        lastSeenAt: DateTime(2026, 12, 12, 10, 0),
        expiresAt: DateTime(2027, 1, 12),
        createdAt: DateTime(2026, 12, 12, 9, 0),
        isCurrent: true,
      ),
      SessionInfo(
        id: 'sess-other',
        userAgent: 'Chrome Web',
        lastSeenAt: DateTime(2026, 12, 11, 18, 0),
        expiresAt: DateTime(2027, 1, 11),
        createdAt: DateTime(2026, 12, 11, 18, 0),
        isCurrent: false,
      ),
    ];
  }

  @override
  Future<int> revokeOtherSessions() async {
    revokedOthers = true;
    return 1;
  }

  @override
  Future<UserPreferences> getPreferences() async {
    return const UserPreferences(
      preferredStyles: ['MINIMAL'],
      preferredColors: ['Noir Void'],
      occasions: ['WORK'],
    );
  }

  @override
  Future<UserPreferences> updatePreferences({
    required List<String> preferredStyles,
    required List<String> preferredColors,
    required List<String> occasions,
  }) async {
    if (failUpdatePreferences) {
      throw Exception('Preferences save failed');
    }
    updatedPreferences = true;
    return UserPreferences(
      preferredStyles: preferredStyles,
      preferredColors: preferredColors,
      occasions: occasions,
    );
  }

  @override
  Future<UserProfile> completeOnboarding() async {
    completedOnboarding = true;
    return UserProfile(onboardingCompletedAt: DateTime(2026, 12, 12));
  }

  @override
  Future<Map<String, String?>> getStoredTokens() async => const {};

  @override
  Future<bool> hasStoredSession() async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;

  @override
  Future<void> completeOnboarding() async {
    await ref.read(authRepositoryProvider).completeOnboarding();
  }
}

void main() {
  testWidgets('P2-TC27: ForgotPasswordScreen submits email to repository', (
    tester,
  ) async {
    final fakeRepo = _FakeAuthRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/forgot',
            routes: [
              GoRoute(
                path: '/forgot',
                builder: (_, _) => const ForgotPasswordScreen(),
              ),
              GoRoute(
                path: '/auth/reset-password',
                builder: (_, _) => const ResetPasswordScreen(),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, 'alice@example.com');
    await tester.tap(find.text('Send Instructions'));
    await tester.pumpAndSettle();

    expect(fakeRepo.lastForgotEmail, 'alice@example.com');
    expect(find.text('Check your inbox'), findsOneWidget);
    expect(find.text('Enter Reset Token'), findsOneWidget);
  });

  testWidgets('P2-TC28: ResetPasswordScreen submits token and new password', (
    tester,
  ) async {
    final fakeRepo = _FakeAuthRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
        child: const MaterialApp(home: ResetPasswordScreen()),
      ),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'reset-token-123');
    await tester.enterText(fields.at(1), 'NewPass1234!');
    await tester.enterText(fields.at(2), 'NewPass1234!');
    await tester.tap(find.widgetWithText(PrimaryButton, 'Reset Password'));
    await tester.pumpAndSettle();

    expect(fakeRepo.lastResetToken, 'reset-token-123');
    expect(fakeRepo.lastResetPassword, 'NewPass1234!');
    expect(fakeRepo.clearedSession, isTrue);
    expect(find.text('Password updated'), findsOneWidget);
  });

  testWidgets('P2-TC29: ActiveSessionsScreen displays sessions and revokes others', (
    tester,
  ) async {
    final fakeRepo = _FakeAuthRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
        child: const MaterialApp(home: ActiveSessionsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pixel 7'), findsOneWidget);
    expect(find.text('Chrome Web'), findsOneWidget);
    expect(find.text('CURRENT'), findsOneWidget);

    await tester.tap(find.text('Sign Out All Other Sessions'));
    await tester.pumpAndSettle();
    expect(fakeRepo.revokedOthers, isTrue);
  });

  testWidgets('P2-TC30: ChangePasswordScreen submits current and new password', (
    tester,
  ) async {
    final fakeRepo = _FakeAuthRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/profile',
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const Scaffold(body: Text('Profile')),
                routes: [
                  GoRoute(
                    path: 'change-password',
                    builder: (_, _) => const ChangePasswordScreen(),
                  ),
                ],
              ),
            ],
            initialExtra: null,
          ),
        ),
      ),
    );

    final router = GoRouter.of(tester.element(find.text('Profile')));
    router.push('/profile/change-password');
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'OldPass123!');
    await tester.enterText(fields.at(1), 'NewPass1234!');
    await tester.enterText(fields.at(2), 'NewPass1234!');
    await tester.tap(find.text('Update Password'));
    await tester.pumpAndSettle();

    expect(fakeRepo.lastCurrentPassword, 'OldPass123!');
    expect(fakeRepo.lastNewPassword, 'NewPass1234!');
    expect(fakeRepo.loggedOut, isTrue);
  });

  testWidgets('P2-TC30b: OnboardingScreen saves preferences before completing onboarding', (
    tester,
  ) async {
    final fakeRepo = _FakeAuthRepository()..failUpdatePreferences = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeRepo),
          authControllerProvider.overrideWith(
            () => _FakeAuthController(
              const AuthState.authenticated(
                userId: 'user-1',
                email: 'user@example.com',
                role: 'CUSTOMER',
                onboardingCompleted: false,
              ),
            ),
          ),
        ],
        child: const MaterialApp(home: OnboardingScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Advance through the 5 onboarding steps and submit
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byType(PrimaryButton));
      await tester.pumpAndSettle();
    }

    // Must not complete onboarding when updatePreferences throws
    expect(fakeRepo.updatedPreferences, isFalse);
    expect(fakeRepo.completedOnboarding, isFalse);
  });

  test('P2-TC31: AuthController clears invalid/revoked cached session on startup', () async {
    final staleRepo = _StaleSessionAuthRepository(failRefresh: true);
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(staleRepo)],
    );
    addTearDown(container.dispose);

    // Before validation completes, state must remain initial (not authenticated)
    expect(container.read(authControllerProvider), isA<AuthStateInitial>());

    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(staleRepo.clearedSession, isTrue);
    expect(
      container.read(authControllerProvider),
      isA<AuthStateUnauthenticated>(),
    );
  });

  test('P2-TC32: AuthController refreshes valid expired access token on startup', () async {
    final refreshRepo = _StaleSessionAuthRepository(failRefresh: false);
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(refreshRepo)],
    );
    addTearDown(container.dispose);

    expect(container.read(authControllerProvider), isA<AuthStateInitial>());
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(refreshRepo.clearedSession, isFalse);
    expect(
      container.read(authControllerProvider),
      isA<AuthStateAuthenticated>(),
    );
  });
}

class _StaleSessionAuthRepository extends _FakeAuthRepository {
  _StaleSessionAuthRepository({required this.failRefresh});
  final bool failRefresh;
  int _meCalls = 0;

  @override
  Future<bool> hasStoredSession() async => true;

  @override
  Future<AuthUser> getCurrentUser() async {
    _meCalls += 1;
    if (_meCalls == 1) {
      throw DioException(
        requestOptions: RequestOptions(path: '/auth/me'),
        response: Response(
          requestOptions: RequestOptions(path: '/auth/me'),
          statusCode: 401,
        ),
      );
    }
    return const AuthUser(
      id: 'user-1',
      email: 'user@example.com',
      role: 'CUSTOMER',
      profile: UserProfile(onboardingCompletedAt: null),
    );
  }

  @override
  Future<AuthResponse> refresh() async {
    if (failRefresh) {
      throw DioException(
        requestOptions: RequestOptions(path: '/auth/refresh'),
        response: Response(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          statusCode: 401,
        ),
      );
    }
    return AuthResponse(
      accessToken: 'fresh-access',
      refreshToken: 'fresh-refresh',
      accessTokenExpiresIn: 900,
      refreshTokenExpiresAt: '2027-01-12T00:00:00.000Z',
      user: const AuthUser(
        id: 'user-1',
        email: 'user@example.com',
        role: 'CUSTOMER',
      ),
    );
  }

  @override
  Future<void> clearSession() async {
    clearedSession = true;
  }
}
