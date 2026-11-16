import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/auth_repository.dart';
import 'auth_providers.dart';

/// Manages the application-wide authentication lifecycle.
///
/// Responsibilities:
/// - Check stored tokens on app start
/// - Login / register / logout
/// - Refresh tokens
/// - Clear session on expiry
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Schedule a post-build initialization to check stored tokens.
    Future.microtask(_initialize);
    return const AuthState.initial();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  /// Checks if there is a valid stored session on app start.
  Future<void> _initialize() async {
    try {
      final hasSession = await _repository.hasStoredSession();

      if (!hasSession) {
        state = const AuthState.unauthenticated();
        return;
      }

      // Attempt to get current user with stored access token.
      final user = await _repository.getCurrentUser();

      state = AuthState.authenticated(
        userId: user.id,
        email: user.email,
        role: user.role,
        onboardingCompleted: user.profile?.onboardingCompleted ?? false,
        displayName: user.profile?.displayName,
      );
    } on DioException {
      // Token expired or invalid — try refresh.
      try {
        await _repository.refresh();
        final user = await _repository.getCurrentUser();

        state = AuthState.authenticated(
          userId: user.id,
          email: user.email,
          role: user.role,
          onboardingCompleted: user.profile?.onboardingCompleted ?? false,
          displayName: user.profile?.displayName,
        );
      } catch (_) {
        await _repository.clearSession();
        state = const AuthState.unauthenticated();
      }
    } catch (_) {
      await _repository.clearSession();
      state = const AuthState.unauthenticated();
    }
  }

  /// Registers a new account and authenticates.
  Future<void> register({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();

    try {
      final response = await _repository.register(email, password);

      // A newly registered account always starts in an un-onboarded state.
      state = AuthState.authenticated(
        userId: response.user.id,
        email: response.user.email,
        role: response.user.role,
        onboardingCompleted: false,
        displayName: null,
      );
    } on DioException catch (e) {
      final message = _extractErrorMessage(e);
      state = AuthState.error(message: message);
    } catch (e) {
      state = AuthState.error(message: e.toString());
    }
  }

  /// Logs in with email and password.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();

    try {
      final response = await _repository.login(email, password);

      // Fetch full user profile after login.
      final user = await _repository.getCurrentUser();

      state = AuthState.authenticated(
        userId: response.user.id,
        email: response.user.email,
        role: response.user.role,
        onboardingCompleted: user.profile?.onboardingCompleted ?? false,
        displayName: user.profile?.displayName,
      );
    } on DioException catch (e) {
      final message = _extractErrorMessage(e);
      state = AuthState.error(message: message);
    } catch (e) {
      state = AuthState.error(message: e.toString());
    }
  }

  /// Logs out the current session.
  Future<void> logout() async {
    try {
      await _repository.logout();
    } catch (_) {
      // Best-effort logout — clear local state regardless.
    }

    await _repository.clearSession();
    state = const AuthState.unauthenticated();
  }

  /// Called by the Dio interceptor when the session has permanently expired.
  void onSessionExpired() {
    state = const AuthState.unauthenticated();
  }

  /// Marks onboarding as completed and refreshes auth state.
  Future<void> completeOnboarding() async {
    await _repository.completeOnboarding();

    if (state case AuthStateAuthenticated(:final userId, :final email, :final role, :final displayName)) {
      state = AuthState.authenticated(
        userId: userId,
        email: email,
        role: role,
        onboardingCompleted: true,
        displayName: displayName,
      );
    }
  }

  /// Updates the display name in the auth state after a profile edit.
  void updateDisplayName(String? displayName) {
    if (state case AuthStateAuthenticated(:final userId, :final email, :final role, :final onboardingCompleted)) {
      state = AuthState.authenticated(
        userId: userId,
        email: email,
        role: role,
        onboardingCompleted: onboardingCompleted,
        displayName: displayName,
      );
    }
  }

  String _extractErrorMessage(DioException e) {
    final data = e.response?.data;

    if (data is Map<String, dynamic>) {
      final message = data['message'];

      if (message is String) {
        return message;
      }
      if (message is List && message.isNotEmpty) {
        return message.map((item) => item.toString()).join('\n');
      }

      final error = data['error'];
      if (error is String) {
        return error;
      }
    }

    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'Connection timed out. Please check your network.',
      DioExceptionType.connectionError =>
        'Unable to reach the server. Please check your connection.',
      DioExceptionType.badResponse =>
        'Server returned an error (${e.response?.statusCode ?? 'unknown'}).',
      _ => 'An unexpected error occurred. Please try again.',
    };
  }
}
