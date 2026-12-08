/// Transport-independent category of a failure. UI and logic branch on this,
/// never on message text or magic status numbers.
enum FailureCode {
  badRequest,
  unauthorized,
  invalidCredentials,
  forbidden,
  notFound,
  conflict,
  validation,
  rateLimited,
  timeout,
  server,
  noConnection,
  cache,
  cancelled,
  unknown,
}
