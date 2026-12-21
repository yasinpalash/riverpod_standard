import 'package:dio/dio.dart';
import 'package:riverpod_standard/core/auth/token_store.dart';
import 'package:riverpod_standard/core/constants/api_constants.dart';
import 'package:riverpod_standard/core/network/request_extras.dart';
import 'package:riverpod_standard/core/network/token_refresher.dart';

/// Adds the bearer token and, on a 401 for a request that carried one, tries
/// one token refresh and replays the request. If the refresh fails the 401
/// continues down the chain (the global error interceptor announces the
/// expired session).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenStore tokenStore,
    required Dio dio,
    TokenRefresher? refresher,
  }) : _tokenStore = tokenStore,
       _dio = dio,
       _refresher = refresher;

  final TokenStore _tokenStore;
  final Dio _dio;
  final TokenRefresher? _refresher;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStore.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers[ApiConstants.authorizationHeader] = _bearer(token);
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final refresher = _refresher;
    final carriedToken = options.headers.keys.any(
      (k) => k.toLowerCase() == ApiConstants.authorizationHeader.toLowerCase(),
    );
    if (refresher == null ||
        err.response?.statusCode != 401 ||
        !carriedToken ||
        options.extra[RequestExtras.authRetried] == true) {
      handler.next(err);
      return;
    }

    if (!await refresher.refresh()) {
      handler.next(err);
      return;
    }

    final token = await _tokenStore.readAccessToken();
    options.extra[RequestExtras.authRetried] = true;
    if (token != null) {
      options.headers[ApiConstants.authorizationHeader] = _bearer(token);
    }
    try {
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  String _bearer(String token) =>
      token.toLowerCase().startsWith('bearer ') ? token : 'Bearer $token';
}
