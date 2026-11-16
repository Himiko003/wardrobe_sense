import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'local_storage.dart';

final class SecureTokenStorage implements LocalStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(
              resetOnError: true,
            ),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
            webOptions: WebOptions(
              dbName: 'WardrobeSenseEncryptedStorage',
              publicKey: 'WardrobeSenseSecureStorage',
            ),
          );

  final FlutterSecureStorage _storage;
  static final Map<String, String> _memoryFallback = <String, String>{};

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  static const String _languageCodeKey = 'user_language_code';
  static const String _hasChosenLanguageKey = 'user_has_chosen_language';
  static const String _devHostKey = 'dev_custom_host';

  @override
  Future<void> initialize() async {
    // flutter_secure_storage initializes lazily; nothing to do.
  }

  @override
  Future<void> clear() async {
    _memoryFallback.clear();
    try {
      await _storage.deleteAll();
    } catch (_) {}
  }

  @override
  Future<void> close() async {
    // No-op for secure storage.
  }

  Future<String?> _safeRead(String key) async {
    try {
      final value = await _storage.read(key: key);
      if (value != null) {
        _memoryFallback[key] = value;
      }
      return value ?? _memoryFallback[key];
    } catch (_) {
      return _memoryFallback[key];
    }
  }

  Future<void> _safeWrite(String key, String value) async {
    _memoryFallback[key] = value;
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      try {
        await _storage.delete(key: key);
        await _storage.write(key: key, value: value);
      } catch (_) {
        // Fallback gracefully to memory store on web crypto/permission failures
      }
    }
  }

  Future<void> _safeDelete(String key) async {
    _memoryFallback.remove(key);
    try {
      await _storage.delete(key: key);
    } catch (_) {}
  }

  Future<String?> getAccessToken() {
    return _safeRead(_accessTokenKey);
  }

  Future<void> setAccessToken(String token) {
    return _safeWrite(_accessTokenKey, token);
  }

  Future<void> deleteAccessToken() {
    return _safeDelete(_accessTokenKey);
  }

  Future<String?> getRefreshToken() {
    return _safeRead(_refreshTokenKey);
  }

  Future<void> setRefreshToken(String token) {
    return _safeWrite(_refreshTokenKey, token);
  }

  Future<void> deleteRefreshToken() {
    return _safeDelete(_refreshTokenKey);
  }

  Future<String?> getUserId() {
    return _safeRead(_userIdKey);
  }

  Future<void> setUserId(String userId) {
    return _safeWrite(_userIdKey, userId);
  }

  Future<void> deleteUserId() {
    return _safeDelete(_userIdKey);
  }

  Future<void> storeSession({
    required String accessToken,
    required String refreshToken,
    required String userId,
  }) async {
    await Future.wait([
      setAccessToken(accessToken),
      setRefreshToken(refreshToken),
      setUserId(userId),
    ]);
  }

  Future<void> clearSession() async {
    await Future.wait([
      deleteAccessToken(),
      deleteRefreshToken(),
      deleteUserId(),
    ]);
  }

  Future<bool> hasSession() async {
    final accessToken = await getAccessToken();
    final refreshToken = await getRefreshToken();

    return accessToken != null && refreshToken != null;
  }

  Future<String?> getLanguageCode() {
    return _safeRead(_languageCodeKey);
  }

  Future<void> setLanguageCode(String code) {
    return _safeWrite(_languageCodeKey, code);
  }

  Future<bool> hasChosenLanguage() async {
    final value = await _safeRead(_hasChosenLanguageKey);
    return value == 'true';
  }

  Future<void> setHasChosenLanguage(bool chosen) {
    return _safeWrite(
      _hasChosenLanguageKey,
      chosen ? 'true' : 'false',
    );
  }

  Future<String?> getDevHost() {
    return _safeRead(_devHostKey);
  }

  Future<void> setDevHost(String? host) {
    if (host == null || host.trim().isEmpty) {
      return _safeDelete(_devHostKey);
    }
    return _safeWrite(_devHostKey, host.trim());
  }
}
