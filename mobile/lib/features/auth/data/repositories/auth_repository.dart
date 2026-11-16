import '../../../../core/storage/secure_token_storage.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_response.dart';
import '../models/auth_user.dart';
import '../models/user_profile.dart';

abstract interface class AuthRepository {
  Future<AuthResponse> register(String email, String password);
  Future<AuthResponse> login(String email, String password);
  Future<void> logout();
  Future<AuthResponse> refresh();
  Future<AuthUser> getCurrentUser();
  Future<bool> hasStoredSession();
  Future<UserProfile> completeOnboarding();
  Future<UserProfile> getProfile();
  Future<UserProfile> updateProfile({
    String? firstName,
    String? lastName,
    String? displayName,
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
