import 'dart:async';

import 'package:dio/dio.dart';
import 'package:riverpod_standard/core/auth/token_store.dart';

/// Exchanges the refresh token for a new access token.
///
/// Uses its own bare [Dio] (no interceptors) so a failing refresh can never
/// trigger another refresh. Concurrent callers share one in-flight request.
class TokenRefresher {
  TokenRefresher({
    required TokenStore tokenStore,
    required Dio dio,
    this.path = '/auth/refresh',
  }) : _tokenStore = tokenStore,
       _dio = dio;

  final TokenStore _tokenStore;
  final Dio _dio;
  final String path;

  Future<bool>? _inFlight;

  /// Returns true when a new access token was stored.
  Future<bool> refresh() =>
      _inFlight ??= _run().whenComplete(() {
        _inFlight = null;
      });

  Future<bool> _run() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null) return false;
    try {
      final res = await _dio.post<dynamic>(
        path,
        data: {'refreshToken': refreshToken},
      );
      final data = res.data;
      if (data is! Map) return false;
      final access = data['accessToken'] ?? data['token'];
      if (access is! String || access.isEmpty) return false;
      final next = data['refreshToken'];
      await _tokenStore.save(
        accessToken: access,
        refreshToken: next is String && next.isNotEmpty ? next : refreshToken,
      );
      return true;
    } on DioException {
      return false;
    }
  }
}
