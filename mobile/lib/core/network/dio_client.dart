import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import '../auth/token_store.dart';
import 'base_dio_provider.dart';
import '../../data/models/auth_models.dart';
import '../../data/remote/auth_api_service.dart';
import '../../features/auth/providers/auth_provider.dart';

final _logger = Logger();

final dioProvider = Provider<Dio>((ref) {
  final baseDio = ref.read(baseDioProvider);
  final dio = Dio(BaseOptions(
    baseUrl: baseDio.options.baseUrl,
    connectTimeout: baseDio.options.connectTimeout,
    receiveTimeout: baseDio.options.receiveTimeout,
    headers: Map<String, dynamic>.from(baseDio.options.headers),
  ));

  final tokenStore = ref.read(tokenStoreProvider);
  final authApiService = ref.read(authApiServiceProvider);
  final authController = ref.read(authProvider);
  Completer<AuthResponse>? refreshCompleter;

  dio.interceptors.add(
    QueuedInterceptorsWrapper(
      onRequest: (options, handler) async {
        final requiresAuth = options.extra['requiresAuth'] != false;
        if (requiresAuth && !_isAuthEndpoint(options.path)) {
          final token = await tokenStore.readAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        _logger.w('HTTP Error ${error.response?.statusCode}: ${error.requestOptions.path}');
        if (!_shouldRefresh(error)) {
          _logger.d('Not attempting refresh for this error');
          handler.next(error);
          return;
        }

        _logger.i('Attempting token refresh after 401 error');
        try {
          final authResponse = await _refreshOrWait(
            authApiService: authApiService,
            tokenStore: tokenStore,
            authController: authController,
            refreshCompleter: refreshCompleter,
            setRefreshCompleter: (value) => refreshCompleter = value,
          );

          _logger.i('Token refresh successful, retrying request');
          final retryResponse = await _retryRequest(
            dio,
            error.requestOptions,
            authResponse.accessToken,
          );
          handler.resolve(retryResponse);
        } catch (e) {
          _logger.e('Token refresh failed, logging out user', error: e);
          handler.next(error);
        }
      },
    ),
  );

  return dio;
});

bool _shouldRefresh(DioException error) {
  final requestOptions = error.requestOptions;
  final statusCode = error.response?.statusCode;
  final requiresAuth = requestOptions.extra['requiresAuth'] != false;
  final alreadyRetried = requestOptions.extra['retriedAfterRefresh'] == true;

  return statusCode == 401 &&
      requiresAuth &&
      !alreadyRetried &&
      !_isAuthEndpoint(requestOptions.path);
}

bool _isAuthEndpoint(String path) {
  return path.contains('/auth/login') ||
      path.contains('/auth/refresh') ||
      path.contains('/auth/logout');
}

Future<AuthResponse> _refreshOrWait({
  required AuthApiService authApiService,
  required TokenStore tokenStore,
  required AuthController authController,
  required Completer<AuthResponse>? refreshCompleter,
  required void Function(Completer<AuthResponse>? value) setRefreshCompleter,
}) async {
  if (refreshCompleter != null) {
    _logger.d('Token refresh already in progress, waiting for result');
    return refreshCompleter.future;
  }

  final completer = Completer<AuthResponse>();
  setRefreshCompleter(completer);

  try {
    final refreshToken = await tokenStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      _logger.e('No refresh token found in storage');
      throw StateError('Missing refresh token');
    }

    _logger.d('Sending refresh token request to backend');
    final authResponse = await authApiService.refreshToken(refreshToken);
    await tokenStore.saveAuthResponse(authResponse);
    authController.applyAuthenticatedSession(authResponse.user);
    _logger.i('Token refreshed successfully');
    completer.complete(authResponse);
    return authResponse;
  } catch (e, st) {
    _logger.e('Token refresh failed, session expired', error: e, stackTrace: st);
    await authController.handleSessionExpired();
    completer.completeError(e, st);
    rethrow;
  } finally {
    setRefreshCompleter(null);
  }
}

Future<Response<dynamic>> _retryRequest(
  Dio dio,
  RequestOptions requestOptions,
  String accessToken,
) {
  final headers = Map<String, dynamic>.from(requestOptions.headers);
  headers['Authorization'] = 'Bearer $accessToken';

  final extra = Map<String, dynamic>.from(requestOptions.extra);
  extra['retriedAfterRefresh'] = true;

  return dio.request<dynamic>(
    requestOptions.path,
    data: requestOptions.data,
    queryParameters: requestOptions.queryParameters,
    cancelToken: requestOptions.cancelToken,
    onReceiveProgress: requestOptions.onReceiveProgress,
    onSendProgress: requestOptions.onSendProgress,
    options: Options(
      method: requestOptions.method,
      headers: headers,
      extra: extra,
      responseType: requestOptions.responseType,
      contentType: requestOptions.contentType,
      receiveDataWhenStatusError: requestOptions.receiveDataWhenStatusError,
      followRedirects: requestOptions.followRedirects,
      validateStatus: requestOptions.validateStatus,
      receiveTimeout: requestOptions.receiveTimeout,
      sendTimeout: requestOptions.sendTimeout,
      listFormat: requestOptions.listFormat,
    ),
  );
}
