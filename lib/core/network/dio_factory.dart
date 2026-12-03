import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../auth/session_events.dart';
import '../config/app_env.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/envelope_interceptor.dart';
import 'interceptors/error_envelope_interceptor.dart';
import 'interceptors/idempotency_interceptor.dart';
import 'interceptors/locale_interceptor.dart';

class DioFactory {
  DioFactory._();

  static Dio create(SessionEvents events) {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppEnv.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
        // 4xx are returned (not thrown) so 401/402/403/409/422/429 can be
        // mapped to Failure. Remember: they arrive in onResponse.
        validateStatus: (s) => s != null && s >= 200 && s < 500,
      ),
    );

    dio.interceptors.addAll([
      EnvelopeInterceptor(),
      LocaleInterceptor(),
      IdempotencyInterceptor(),
      AuthInterceptor(events),
      ErrorEnvelopeInterceptor(events),
      if (kDebugMode)
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
        ),
    ]);
    return dio;
  }
}
