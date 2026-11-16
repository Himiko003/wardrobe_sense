/// Represents a structured error response from the backend API.
final class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.message,
    this.error,
  });

  final int statusCode;
  final String message;
  final String? error;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isValidationError => statusCode == 400;
  bool get isServerError => statusCode >= 500;

  @override
  String toString() => 'ApiException($statusCode): $message';

  /// Attempts to parse a Dio response error body into an [ApiException].
  /// Falls back to a generic message if the body is not in expected format.
  static ApiException fromResponseData(int statusCode, dynamic data) {
    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      final message = switch (msg) {
        String s => s,
        List list when list.isNotEmpty =>
          list.map((e) => e.toString()).join('\n'),
        _ => data['error'] as String? ?? 'An unexpected error occurred.',
      };

      return ApiException(
        statusCode: statusCode,
        message: message,
        error: data['error'] as String?,
      );
    }

    return ApiException(
      statusCode: statusCode,
      message: 'An unexpected error occurred.',
    );
  }
}
