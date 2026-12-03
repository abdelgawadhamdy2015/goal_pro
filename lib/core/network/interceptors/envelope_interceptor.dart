import 'package:dio/dio.dart';

/// 4xx are returned (not thrown) because of validateStatus, so make sure an
/// empty / non-JSON error body still looks like an envelope.
class EnvelopeInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final status = response.statusCode ?? 0;
    if (status >= 400 && response.data is! Map) {
      response.data = {
        'success': false,
        'message': response.statusMessage,
      };
    }
    handler.next(response);
  }
}
