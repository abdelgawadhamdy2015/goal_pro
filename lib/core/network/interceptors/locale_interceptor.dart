import 'package:dio/dio.dart';

/// Current app language, kept in sync from GoalProApp.build().
abstract final class LocaleHolder {
  static String code = 'en'; // 'ar' | 'en'
}

class LocaleInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] = LocaleHolder.code;
    handler.next(options);
  }
}
