import 'failure.dart';

/// Thrown for non-2xx responses that Dio let through (validateStatus < 500).
class ApiException implements Exception {
  const ApiException(this.failure);
  final Failure failure;
}
