import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../models/auth_response.dart';
import '../models/auth_user.dart';
import '../models/session_info.dart';
import '../models/user_preferences.dart';
import '../models/user_profile.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthResponse> register(String email, String password);
  Future<AuthResponse> login(String email, String password);
  Future<AuthResponse> refresh(String refreshToken);
  Future<void> logout(String accessToken);
  Future<AuthUser> getCurrentUser(String accessToken);
  Future<DateTime?> getEmailVerifiedAt(String accessToken);
  Future<String> forgotPassword(String email);
  Future<String> resetPassword({
    required String token,
    required String newPassword,
  });
  Future<DateTime?> verifyEmail(String token);
  Future<({bool verified, String message})> resendVerification(
    String accessToken,
  );
  Future<AuthResponse> changePassword({
    required String accessToken,
    required String currentPassword,
    required String newPassword,
  });
  Future<List<SessionInfo>> listSessions(String accessToken);
  Future<void> revokeSession({
    required String accessToken,
    required String sessionId,
  });
  Future<int> revokeOtherSessions(String accessToken);
  Future<UserProfile> completeOnboarding(String accessToken);
  Future<UserProfile> getProfile(String accessToken);
  Future<UserProfile> updateProfile({
    required String accessToken,
    String? firstName,
    String? lastName,
    String? displayName,
  });
  Future<UserProfile> uploadAvatar({
    required String accessToken,
    required Uint8List bytes,
    required String filename,
    required String mimeType,
  });
  Future<UserProfile> deleteAvatar(String accessToken);
  Future<UserPreferences> getPreferences(String accessToken);
  Future<UserPreferences> updatePreferences({
    required String accessToken,
    required List<String> preferredStyles,
    required List<String> preferredColors,
    required List<String> occasions,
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

  @override
  Future<DateTime?> getEmailVerifiedAt(String accessToken) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/auth/me',
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    final map = _requireMap(response.data, 'get email verification status');
    final raw = map['emailVerifiedAt'] as String?;
    return raw != null ? DateTime.tryParse(raw) : null;
  }

  @override
  Future<String> forgotPassword(String email) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/forgot-password',
      data: {'email': email},
    );
    final map = _requireMap(response.data, 'forgot password');
    return map['message'] as String? ??
        'If an account with that email exists, password reset instructions have been sent.';
  }

  @override
  Future<String> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/reset-password',
      data: {'token': token, 'newPassword': newPassword},
    );
    final map = _requireMap(response.data, 'reset password');
    return map['message'] as String? ?? 'Password has been reset.';
  }

  @override
  Future<DateTime?> verifyEmail(String token) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/verify-email',
      data: {'token': token},
    );
    final map = _requireMap(response.data, 'verify email');
    final raw = map['emailVerifiedAt'] as String?;
    return raw != null ? DateTime.tryParse(raw) : DateTime.now();
  }

  @override
  Future<({bool verified, String message})> resendVerification(
    String accessToken,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/resend-verification',
      data: const <String, dynamic>{},
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    final map = _requireMap(response.data, 'resend verification');
    return (
      verified: map['verified'] as bool? ?? false,
      message: map['message'] as String? ?? 'Verification email sent.',
    );
  }

  @override
  Future<AuthResponse> changePassword({
    required String accessToken,
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    return AuthResponse.fromJson(_requireMap(response.data, 'change password'));
  }

  @override
  Future<List<SessionInfo>> listSessions(String accessToken) async {
    final response = await _dio.get<List<dynamic>>(
      '/auth/sessions',
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    final list = response.data ?? const <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(SessionInfo.fromJson)
        .toList();
  }

  @override
  Future<void> revokeSession({
    required String accessToken,
    required String sessionId,
  }) async {
    await _dio.delete<Map<String, dynamic>>(
      '/auth/sessions/$sessionId',
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
  }

  @override
  Future<int> revokeOtherSessions(String accessToken) async {
    final response = await _dio.delete<Map<String, dynamic>>(
      '/auth/sessions',
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    final map = _requireMap(response.data, 'revoke other sessions');
    return (map['revokedCount'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<UserProfile> uploadAvatar({
    required String accessToken,
    required Uint8List bytes,
    required String filename,
    required String mimeType,
  }) async {
    final parts = mimeType.split('/');
    final mediaType = parts.length == 2
        ? DioMediaType(parts[0], parts[1])
        : DioMediaType('image', 'jpeg');
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: filename,
        contentType: mediaType,
      ),
    });
    final response = await _dio.post<Map<String, dynamic>>(
      '/users/me/avatar',
      data: formData,
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    return UserProfile.fromJson(_requireMap(response.data, 'upload avatar'));
  }

  @override
  Future<UserProfile> deleteAvatar(String accessToken) async {
    final response = await _dio.delete<Map<String, dynamic>>(
      '/users/me/avatar',
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    return UserProfile.fromJson(_requireMap(response.data, 'delete avatar'));
  }

  @override
  Future<UserPreferences> getPreferences(String accessToken) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/users/me/preferences',
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    return UserPreferences.fromJson(_requireMap(response.data, 'get preferences'));
  }

  @override
  Future<UserPreferences> updatePreferences({
    required String accessToken,
    required List<String> preferredStyles,
    required List<String> preferredColors,
    required List<String> occasions,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/users/me/preferences',
      data: {
        'preferredStyles': preferredStyles,
        'preferredColors': preferredColors,
        'occasions': occasions,
      },
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    return UserPreferences.fromJson(_requireMap(response.data, 'update preferences'));
  }

  Map<String, dynamic> _requireMap(Map<String, dynamic>? value, String operation) {
    if (value == null) {
      throw FormatException('Empty response while attempting to $operation.');
    }
    return value;
  }
}
