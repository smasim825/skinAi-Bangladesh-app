/// Typed exceptions for API & network failures, with user-friendly messages
/// that never expose internal server stack traces or secrets.
class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.messageEn,
    required this.messageBn,
    this.statusCode,
    this.retryable = true,
  });

  final String code;
  final String messageEn;
  final String messageBn;
  final int? statusCode;
  final bool retryable;

  @override
  String toString() => 'ApiException($code, status=$statusCode): $messageEn';
}
