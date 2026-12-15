import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import '../../../core/app/app_globals.dart';
import '../../../core/auth/token_store.dart';
import '../../../core/error/error_messages.dart';
import '../../../data/models/auth_models.dart';
import '../../../data/remote/auth_api_service.dart';

final _logger = Logger();

enum AuthStatus {
  loading,
  authenticated,
  unauthenticated,
}

final authProvider = ChangeNotifierProvider<AuthController>((ref) {
  return AuthController(
    ref.read(authApiServiceProvider),
    ref.read(tokenStoreProvider),
  );
});

class AuthController extends ChangeNotifier {
  AuthController(this._authApi, this._tokenStore) {
    _hydrate();
  }

  final AuthApiService _authApi;
  final TokenStore _tokenStore;

  AuthStatus _status = AuthStatus.loading;
  UserModel? _user;
  Object? _error;
  bool _sessionExpiredNoticeShown = false;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  Object? get error => _error;

  bool get isLoading => _status == AuthStatus.loading;
  bool get isAuthenticated =>
      _status == AuthStatus.authenticated && _user != null;

  Future<void> _hydrate() async {
    try {
      _logger.i('Hydrating auth state from storage');
      final hasSession = await _tokenStore.hasSession();
      if (!hasSession) {
        _logger.i('No session found, user is unauthenticated');
        _status = AuthStatus.unauthenticated;
        _user = null;
      } else {
        _user = await _tokenStore.readUser();
        _status = _user == null
            ? AuthStatus.unauthenticated
            : AuthStatus.authenticated;
        _logger.i('Session found, user: ${_user?.email}');
      }
      _error = null;
    } catch (e) {
      _logger.e('Error hydrating auth state', error: e);
      _error = e;
      _user = null;
      _status = AuthStatus.unauthenticated;
      await _tokenStore.clear();
    }

    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _logger.i('Login attempt for: $email');
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final response = await _authApi.login(email, password);
      await _tokenStore.saveAuthResponse(response);
      _applyAuthenticatedSession(response.user);
      _logger.i('Login successful for: $email');
    } catch (e) {
      _logger.e('Login failed for: $email', error: e);
      _error = e;
      _user = null;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> logout() async {
    _logger.i('Logout initiated');
    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken != null && refreshToken.isNotEmpty) {
      try {
        await _authApi.logout(refreshToken);
      } catch (e) {
        _logger.w('Logout API call failed, but clearing local session anyway', error: e);
      }
    }

    await _tokenStore.clear();
    _user = null;
    _error = null;
    _status = AuthStatus.unauthenticated;
    _sessionExpiredNoticeShown = false;
    _logger.i('Logout completed');
    notifyListeners();
  }

  void applyAuthenticatedSession(UserModel user) {
    _applyAuthenticatedSession(user);
  }

  Future<void> handleSessionExpired() async {
    _logger.w('Session expired, clearing auth state');
    if (_status == AuthStatus.unauthenticated && _sessionExpiredNoticeShown) {
      _logger.d('Session already expired notice shown, skipping');
      return;
    }

    await _tokenStore.clear();
    _user = null;
    _error = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();

    if (!_sessionExpiredNoticeShown) {
      _sessionExpiredNoticeShown = true;
      _logger.i('Showing session expired notice to user');
      appScaffoldMessengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(ErrorMessages.sessionExpired),
          ),
        );
    }
  }

  void _applyAuthenticatedSession(UserModel user) {
    _user = user;
    _error = null;
    _status = AuthStatus.authenticated;
    _sessionExpiredNoticeShown = false;
    notifyListeners();
  }
}
