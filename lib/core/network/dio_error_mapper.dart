import 'package:dio/dio.dart';

import '../error/failure.dart';

/// Maps transport / HTTP errors (401/402/403/409/422/429/5xx) into [Failure].
Failure mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const Failure(type: FailureType.network);
    default:
      break;
  }

  final data = e.response?.data;
  String? message;
  String? errorCode;
  var errors = <String, List<String>>{};
  if (data is Map) {
    final m = data['message'];
    if (m is String) message = m;
    final c = data['code'];
    if (c is String) errorCode = c;
    final raw = data['errors'];
    if (raw is Map) {
      errors = raw.map(
        (k, v) => MapEntry(
          k.toString(),
          v is List ? v.map((x) => x.toString()).toList() : [v.toString()],
        ),
      );
    }
  }
  return Failure.fromStatus(
    e.response?.statusCode,
    message: message,
    errorCode: errorCode,
    fieldErrors: errors,
  );
}
