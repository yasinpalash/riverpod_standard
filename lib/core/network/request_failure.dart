/// What gets reported to crash tooling for a failed request. Deliberately
/// small: no headers, body or query string, so credentials never leave the app
/// through error reports (unlike a raw `DioException`).
class RequestFailure implements Exception {
  const RequestFailure({
    required this.method,
    required this.endpoint,
    required this.type,
    this.statusCode,
  });

  final String method;
  final String endpoint;
  final String type;
  final int? statusCode;

  @override
  String toString() =>
      'RequestFailure($method $endpoint, status ${statusCode ?? '-'}, $type)';
}
