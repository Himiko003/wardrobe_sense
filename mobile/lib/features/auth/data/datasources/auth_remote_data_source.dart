import 'package:dio/dio.dart';

import '../models/auth_response.dart';
import '../models/auth_user.dart';
import '../models/user_profile.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthResponse> register(String email, String password);
  Future<AuthResponse> login(String email, String password);
  Future<AuthResponse> refresh(String refreshToken);
  Future<void> logout(String accessToken);
  Future<AuthUser> getCurrentUser(String accessToken);
  Future<UserProfile> completeOnboarding(String accessToken);
  Future<UserProfile> getProfile(String accessToken);
  Future<UserProfile> updateProfile({
    required String accessToken,
    String? firstName,
    String? lastName,
    String? displayName,
  });
}

final class DioAuthRemoteDataSource implements AuthRemoteDataSource {
  DioAuthRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<AuthResponse> register(String email, String password) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: {'email': email, 'password': password},
    );
    return AuthResponse.fromJson(_requireMap(response.data, 'register'));
  }

  @override
  Future<AuthResponse> login(String email, String password) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return AuthResponse.fromJson(_requireMap(response.data, 'login'));
  }

  @override
  Future<AuthResponse> refresh(String refreshToken) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: {'refreshToken': refreshToken},
    );
    return AuthResponse.fromJson(_requireMap(response.data, 'refresh token'));
  }

  @override
  Future<void> logout(String accessToken) async {
    await _dio.post<void>(
      '/auth/logout',
      data: const <String, dynamic>{},
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
  }

  @override
  Future<AuthUser> getCurrentUser(String accessToken) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/auth/me',
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    return AuthUser.fromJson(_requireMap(response.data, 'get current user'));
  }

  @override
  Future<UserProfile> completeOnboarding(String accessToken) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/users/me/onboarding/complete',
      data: const <String, dynamic>{},
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    return UserProfile.fromJson(_requireMap(response.data, 'complete onboarding'));
  }

  @override
  Future<UserProfile> getProfile(String accessToken) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/users/me/profile',
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    return UserProfile.fromJson(_requireMap(response.data, 'get profile'));
  }

  @override
  Future<UserProfile> updateProfile({
    required String accessToken,
    String? firstName,
    String? lastName,
    String? displayName,
  }) async {
    final data = <String, dynamic>{};
    if (firstName != null) data['firstName'] = firstName;
    if (lastName != null) data['lastName'] = lastName;
    if (displayName != null) data['displayName'] = displayName;

    final response = await _dio.patch<Map<String, dynamic>>(
      '/users/me/profile',
      data: data,
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    return UserProfile.fromJson(_requireMap(response.data, 'update profile'));
  }

  Map<String, dynamic> _requireMap(Map<String, dynamic>? value, String operation) {
    if (value == null) {
      throw FormatException('Empty response while attempting to $operation.');
    }
    return value;
  }
}
