import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureTokenStorage {
  static const String _accessKey = 'jwt_access_token';
  static const String _refreshKey = 'jwt_refresh_token';

  final FlutterSecureStorage _storage;
  final Map<String, String> _memoryFallback = {};

  SecureTokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<String?> readAccessToken() => _read(_accessKey);
  Future<String?> readRefreshToken() => _read(_refreshKey);

  Future<void> saveTokens({String? accessToken, String? refreshToken}) async {
    if (accessToken != null) {
      await _write(_accessKey, accessToken);
    }
    if (refreshToken != null) {
      await _write(_refreshKey, refreshToken);
    }
  }

  Future<void> clearTokens() async {
    _memoryFallback.remove(_accessKey);
    _memoryFallback.remove(_refreshKey);
    try {
      await _storage.delete(key: _accessKey);
      await _storage.delete(key: _refreshKey);
    } on MissingPluginException {
      // Headless widget tests without native secure storage channel
    } catch (_) {}
  }

  Future<String?> _read(String key) async {
    try {
      final value = await _storage.read(key: key);
      if (value != null) return value;
    } on MissingPluginException {
      // Headless widget tests without native secure storage channel
    } catch (_) {}
    return _memoryFallback[key];
  }

  Future<void> _write(String key, String value) async {
    _memoryFallback[key] = value;
    try {
      await _storage.write(key: key, value: value);
    } on MissingPluginException {
      // Headless widget tests without native secure storage channel
    } catch (_) {}
  }
}
