import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/token_store.dart';
import '../../core/network/dio_client.dart';
import '../models/auth_models.dart';
import '../remote/api_service.dart';
import '../remote/auth_api_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiService(dio);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.read(authApiServiceProvider),
    ref.read(tokenStoreProvider),
  );
});

class AuthRepository {
  AuthRepository(this._authApi, this._tokenStore);

  final AuthApiService _authApi;
  final TokenStore _tokenStore;

  Future<AuthResponse> login(String email, String password) async {
    final response = await _authApi.login(email, password);
    await _tokenStore.saveAuthResponse(response);
    return response;
  }

  Future<AuthResponse> renewSession() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw StateError('Missing refresh token');
    }

    final response = await _authApi.refreshToken(refreshToken);
    await _tokenStore.saveAuthResponse(response);
    return response;
  }

  Future<void> logoutCurrentSession({bool notifyServer = true}) async {
    final refreshToken = await _tokenStore.readRefreshToken();

    if (notifyServer && refreshToken != null && refreshToken.isNotEmpty) {
      try {
        await _authApi.logout(refreshToken);
      } catch (_) {
        // Logout should still succeed locally even if the network call fails.
      }
    }

    await _tokenStore.clear();
  }

  Future<bool> hasStoredSession() => _tokenStore.hasSession();

  Future<UserModel?> getStoredUser() => _tokenStore.readUser();

  Future<void> clearLocalSession() => _tokenStore.clear();
}
