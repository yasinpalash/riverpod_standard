/// Keys for `RequestOptions.extra`, shared by interceptors.
class RequestExtras {
  const RequestExtras._();

  /// Set to `true` on a request to opt out of automatic retry.
  static const String disableRetry = 'disableRetry';

  /// Set by [RetryInterceptor] on attempts whose failure it will handle, so
  /// the global error interceptor reports once, for the final outcome.
  static const String deferErrorHandling = 'deferErrorHandling';

  /// Set by [AuthInterceptor] once a request was replayed after a token
  /// refresh, so a second 401 is not refreshed again.
  static const String authRetried = 'authRetried';
}
