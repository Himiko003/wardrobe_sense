import 'dart:typed_data';

import '../../../../core/storage/secure_token_storage.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_response.dart';
import '../models/auth_user.dart';
import '../models/session_info.dart';
import '../models/user_preferences.dart';
import '../models/user_profile.dart';

abstract interface class AuthRepository {
  Future<AuthResponse> register(String email, String password);
  Future<AuthResponse> login(String email, String password);
  Future<void> logout();
  Future<AuthResponse> refresh();
  Future<AuthUser> getCurrentUser();
  Future<DateTime?> getEmailVerifiedAt();
  Future<bool> hasStoredSession();
  Future<String> forgotPassword(String email);
  Future<String> resetPassword({
    required String token,
    required String newPassword,
  });
  Future<DateTime?> verifyEmail(String token);
  Future<({bool verified, String message})> resendVerification();
  Future<AuthResponse> changePassword({
    required String currentPassword,
    required String newPassword,
  });
  Future<List<SessionInfo>> listSessions();
  Future<void> revokeSession(String sessionId);
  Future<int> revokeOtherSessions();
  Future<UserProfile> completeOnboarding();
  Future<UserProfile> getProfile();
  Future<UserProfile> updateProfile({
    String? firstName,
    String? lastName,
    String? displayName,
  });
  Future<UserProfile> uploadAvatar({
    required Uint8List bytes,
    required String filename,
    required String mimeType,
  });
  Future<UserProfile> deleteAvatar();
  Future<UserPreferences> getPreferences();
  Future<UserPreferences> updatePreferences({
    required List<String> preferredStyles,
    required List<String> preferredColors,
    required List<String> occasions,
  });
  Future<Map<String, String?>> getStoredTokens();
  Future<void> clearSession();
}

final class DefaultAuthRepository implements AuthRepository {
  DefaultAuthRepository({
    required AuthRemoteDataSource remote,
    required SecureTokenStorage tokenStorage,
  }) : _remoteDataSource = remote,
       _secureStorage = tokenStorage;

  final AuthRemoteDataSource _remoteDataSource;
  final SecureTokenStorage _secureStorage;

  @override
  Future<AuthResponse> register(String email, String password) async {
    final response = await _remoteDataSource.register(email, password);
    await _storeSession(response);
    return response;
  }

  @override
  Future<AuthResponse> login(String email, String password) async {
    final response = await _remoteDataSource.login(email, password);
    await _storeSession(response);
    return response;
  }

  @override
  Future<void> logout() async {
    final token = await _secureStorage.getAccessToken();
    if (token != null) {
      try {
        await _remoteDataSource.logout(token);
      } catch (_) {
        // Ignore logout errors if the token is already invalid
      }
    }
    await clearSession();
  }

  @override
  Future<AuthResponse> refresh() async {
    final refreshToken = await _secureStorage.getRefreshToken();
    if (refreshToken == null) {
      throw Exception('No refresh token found');
    }

    final response = await _remoteDataSource.refresh(refreshToken);
    await _storeSession(response);
    return response;
  }

  @override
  Future<AuthUser> getCurrentUser() async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }

    return _remoteDataSource.getCurrentUser(token);
  }

  @override
  Future<bool> hasStoredSession() async {
    return _secureStorage.hasSession();
  }

  @override
  Future<UserProfile> completeOnboarding() async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }
    return _remoteDataSource.completeOnboarding(token);
  }

  @override
  Future<UserProfile> getProfile() async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }
    return _remoteDataSource.getProfile(token);
  }

  @override
  Future<UserProfile> updateProfile({
    String? firstName,
    String? lastName,
    String? displayName,
  }) async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }
    return _remoteDataSource.updateProfile(
      accessToken: token,
      firstName: firstName,
      lastName: lastName,
      displayName: displayName,
    );
  }

  @override
  Future<DateTime?> getEmailVerifiedAt() async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }
    return _remoteDataSource.getEmailVerifiedAt(token);
  }

  @override
  Future<String> forgotPassword(String email) {
    return _remoteDataSource.forgotPassword(email);
  }

  @override
  Future<String> resetPassword({
    required String token,
    required String newPassword,
  }) {
    return _remoteDataSource.resetPassword(
      token: token,
      newPassword: newPassword,
    );
  }

  @override
  Future<DateTime?> verifyEmail(String token) {
    return _remoteDataSource.verifyEmail(token);
  }

  @override
  Future<({bool verified, String message})> resendVerification() async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }
    return _remoteDataSource.resendVerification(token);
  }

  @override
  Future<AuthResponse> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }
    final response = await _remoteDataSource.changePassword(
      accessToken: token,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    await _storeSession(response);
    return response;
  }

  @override
  Future<List<SessionInfo>> listSessions() async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }
    return _remoteDataSource.listSessions(token);
  }

  @override
  Future<void> revokeSession(String sessionId) async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }
    return _remoteDataSource.revokeSession(
      accessToken: token,
      sessionId: sessionId,
    );
  }

  @override
  Future<int> revokeOtherSessions() async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }
    return _remoteDataSource.revokeOtherSessions(token);
  }

  @override
  Future<UserProfile> uploadAvatar({
    required Uint8List bytes,
    required String filename,
    required String mimeType,
  }) async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }
    return _remoteDataSource.uploadAvatar(
      accessToken: token,
      bytes: bytes,
      filename: filename,
      mimeType: mimeType,
    );
  }

  @override
  Future<UserProfile> deleteAvatar() async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }
    return _remoteDataSource.deleteAvatar(token);
  }

  @override
  Future<UserPreferences> getPreferences() async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }
    return _remoteDataSource.getPreferences(token);
  }

  @override
  Future<UserPreferences> updatePreferences({
    required List<String> preferredStyles,
    required List<String> preferredColors,
    required List<String> occasions,
  }) async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      throw Exception('No access token found');
    }
    return _remoteDataSource.updatePreferences(
      accessToken: token,
      preferredStyles: preferredStyles,
      preferredColors: preferredColors,
      occasions: occasions,
    );
  }

  @override
  Future<Map<String, String?>> getStoredTokens() async {
    return {
      'access_token': await _secureStorage.getAccessToken(),
      'refresh_token': await _secureStorage.getRefreshToken(),
      'user_id': await _secureStorage.getUserId(),
    };
  }

  @override
  Future<void> clearSession() async {
    await _secureStorage.clearSession();
  }

  Future<void> _storeSession(AuthResponse response) async {
    await _secureStorage.storeSession(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
      userId: response.user.id,
    );
  }
}
