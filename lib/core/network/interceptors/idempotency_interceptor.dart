import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// Adds an Idempotency-Key to every unsafe request. A caller that retries the
/// same logical operation can pass its own key in `headers` to reuse it.
class IdempotencyInterceptor extends Interceptor {
  static const _unsafe = {'POST', 'PUT', 'PATCH', 'DELETE'};
  static const _uuid = Uuid();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_unsafe.contains(options.method.toUpperCase())) {
      options.headers.putIfAbsent('Idempotency-Key', () => _uuid.v4());
    }
    handler.next(options);
  }
}
