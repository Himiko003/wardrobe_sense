import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_state.freezed.dart';

@freezed
sealed class AuthState with _$AuthState {
  /// App is still checking stored tokens on startup.
  const factory AuthState.initial() = AuthStateInitial;

  /// Token validation / login / register is in progress.
  const factory AuthState.loading() = AuthStateLoading;

  /// User is authenticated. Carries core identity info.
  const factory AuthState.authenticated({
    required String userId,
    required String email,
    required String role,
    required bool onboardingCompleted,
    String? displayName,
  }) = AuthStateAuthenticated;

  /// User is not authenticated.
  const factory AuthState.unauthenticated() = AuthStateUnauthenticated;

  /// An error occurred during an auth operation.
  const factory AuthState.error({required String message}) = AuthStateError;
}

extension AuthStateX on AuthState {
  bool get isAuthenticated => this is AuthStateAuthenticated;

  bool get isLoading =>
      this is AuthStateLoading || this is AuthStateInitial;

  String? get userId => switch (this) {
    AuthStateAuthenticated(:final userId) => userId,
    _ => null,
  };

  bool get needsOnboarding => switch (this) {
    AuthStateAuthenticated(:final onboardingCompleted) =>
      !onboardingCompleted,
    _ => false,
  };
}
