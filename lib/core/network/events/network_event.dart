enum NetworkEventType { unauthorized, serverError }

class NetworkEvent {
  const NetworkEvent({required this.type, this.statusCode, this.endpoint});

  final NetworkEventType type;
  final int? statusCode;
  final String? endpoint;
}
