/// Thrown when a backend API call fails. [message] is safe to show to the
/// user; [statusCode] is the HTTP status when the server responded (null for
/// network-level failures).
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Thrown when an auth API call fails. Kept as a subclass so existing
/// `on AuthApiException catch` clauses in the auth bloc keep working.
class AuthApiException extends ApiException {
  const AuthApiException(super.message, {super.statusCode});

  @override
  String toString() => 'AuthApiException: $message';
}

/// Thrown by contention-sensitive writes (task accept, pledges, application
/// accept/reject, verification) when the device is offline — these actions
/// must hit the server and cannot be queued.
class OfflineException extends ApiException {
  const OfflineException([
    super.message =
        "You're offline. Please connect to the internet and try again.",
  ]);

  @override
  String toString() => 'OfflineException: $message';
}
