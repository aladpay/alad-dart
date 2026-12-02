/// Thrown for API errors (non-2xx responses).
class AladException implements Exception {
  AladException(this.message, {this.statusCode = 0, this.body});

  final String message;
  final int statusCode;
  final Map<String, dynamic>? body;

  @override
  String toString() => 'AladException($statusCode): $message';
}
