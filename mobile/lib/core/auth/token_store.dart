import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/models/auth_models.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final tokenStoreProvider = Provider<TokenStore>((ref) {
  return TokenStore(ref.read(secureStorageProvider));
});

class TokenStore {
  TokenStore(this._storage);

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userKey = 'auth_user';

  final FlutterSecureStorage _storage;

  Future<void> saveAuthResponse(AuthResponse response) {
    return saveSession(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
      user: response.user,
    );
  }

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required UserModel user,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
    await _storage.write(key: _userKey, value: jsonEncode(user.toJson()));
  }

  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  Future<String?> readRefreshToken() => _storage.read(key: _refreshTokenKey);

  Future<UserModel?> readUser() async {
    final rawUser = await _storage.read(key: _userKey);
    if (rawUser == null || rawUser.isEmpty) {
      return null;
    }

    try {
      final json = jsonDecode(rawUser) as Map<String, dynamic>;
      return UserModel.fromJson(json);
    } catch (_) {
      await clear();
      return null;
    }
  }

  Future<bool> hasSession() async {
    final accessToken = await readAccessToken();
    final refreshToken = await readRefreshToken();
    final user = await readUser();

    return (accessToken?.isNotEmpty ?? false) &&
        (refreshToken?.isNotEmpty ?? false) &&
        user != null;
  }

  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _userKey);
  }
}
