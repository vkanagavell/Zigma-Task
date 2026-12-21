/// Error thrown by the API layer. The UI only shows [message].
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  /// Field errors from the server, for example {"email": "Email already exists"}
  final Map<String, String> errors;

  /// true when the phone could not reach the server (no internet, timeout...)
  final bool isNetwork;

  const ApiException(
    this.message, {
    this.statusCode,
    this.errors = const {},
    this.isNetwork = false,
  });

  @override
  String toString() => message;
}

String errorText(Object e) =>
    e is ApiException ? e.message : 'Something went wrong. Please try again';
