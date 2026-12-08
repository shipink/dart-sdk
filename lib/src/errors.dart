/// The `code` values of [ShipinkApiException] that are worth branching on.
abstract final class ErrorCode {
  /// The request is not valid; see [ShipinkApiException.details].
  static const invalidInput = 'INVALID_INPUT';

  static const notFound = 'NOT_FOUND';

  /// The credentials of a carrier account are wrong.
  static const credentialsInvalid = 'CREDENTIALS_INVALID';

  /// The carrier is down. Nothing was created; safe to send again.
  static const carrierUnavailable = 'CARRIER_UNAVAILABLE';

  /// The carrier did not answer in time. Nothing was created; safe to send again.
  static const shipmentCarrierRequestTimeout =
      'SHIPMENT_CARRIER_REQUEST_TIMEOUT';
}

/// One problem the API found in a request.
class ErrorDetail {
  const ErrorDetail(this.field, this.error);

  /// The field of the request, e.g. `packages[0].weight`, or `carrier_error`.
  final String field;

  final String error;

  @override
  String toString() => '$field: $error';
}

/// Everything the SDK throws, except [ArgumentError] for a wrong argument.
class ShipinkException implements Exception {
  ShipinkException(this.message, {this.cause});

  final String message;

  /// The error underneath, when there is one.
  final Object? cause;

  @override
  String toString() => 'ShipinkException: $message';
}

/// The API answered with an error.
class ShipinkApiException extends ShipinkException {
  ShipinkApiException(
    this.status,
    this.code,
    String message, {
    this.details = const [],
    this.body,
  }) : super(message);

  /// The HTTP status.
  final int status;

  /// See [ErrorCode]. Branch on this, not on the message: the message is localized.
  final String? code;

  final List<ErrorDetail> details;

  /// The start of the raw answer.
  final String? body;

  /// Whether the API says nothing happened and the request can be sent again.
  bool get isRetryable =>
      code == ErrorCode.carrierUnavailable ||
      code == ErrorCode.shipmentCarrierRequestTimeout;

  /// The carrier's own message, when there is one.
  String? get carrierError {
    for (final detail in details) {
      if (detail.field == 'carrier_error') return detail.error;
    }
    return null;
  }

  @override
  String toString() =>
      'ShipinkApiException($status${code == null ? '' : ' $code'}): $message';
}

/// The username or the password is wrong.
class ShipinkAuthException extends ShipinkApiException {
  ShipinkAuthException(super.status, super.code, super.message, {super.body});
}

/// The time limit ran out. The request may still have been processed.
class ShipinkTimeoutException extends ShipinkException {
  ShipinkTimeoutException(super.message);

  factory ShipinkTimeoutException.of(
    String method,
    String path,
    Duration limit,
  ) {
    final ms = limit.inMilliseconds;
    final seconds = ms % 1000 == 0 ? '${ms ~/ 1000}' : '${ms / 1000}';
    return ShipinkTimeoutException(
      'No answer to $method $path within $seconds s; the request may still '
      'have been processed, check before sending it again.',
    );
  }
}

/// The API could not be reached, or the connection broke.
class ShipinkConnectionException extends ShipinkException {
  ShipinkConnectionException(super.message, {super.cause});
}
