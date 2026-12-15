import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import '../../core/network/base_dio_provider.dart';
import '../models/auth_models.dart';

final _logger = Logger();

final authApiServiceProvider = Provider<AuthApiService>((ref) {
  return AuthApiService(ref.read(baseDioProvider));
});

class AuthApiService {
  AuthApiService(this._dio);

  final Dio _dio;

  Future<AuthResponse> login(String email, String password) async {
    _logger.i('Attempting login for email: $email');
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      _logger.i('Login successful');
      return AuthResponse.fromJson(response.data);
    } catch (e) {
      _logger.e('Login failed', error: e);
      rethrow;
    }
  }

  Future<AuthResponse> refreshToken(String refreshToken) async {
    _logger.i('Attempting to refresh token');
    try {
      final response = await _dio.post('/auth/refresh', data: {
        'refreshToken': refreshToken,
      });
      _logger.i('Token refresh successful');
      return AuthResponse.fromJson(response.data);
    } catch (e) {
      _logger.e('Token refresh failed', error: e);
      rethrow;
    }
  }

  Future<void> logout(String refreshToken) async {
    _logger.i('Attempting logout');
    try {
      await _dio.post('/auth/logout', data: {
        'refreshToken': refreshToken,
      });
      _logger.i('Logout successful');
    } catch (e) {
      _logger.e('Logout failed', error: e);
      rethrow;
    }
  }
}
