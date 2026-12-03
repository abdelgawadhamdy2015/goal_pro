import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../storage/token_storage.dart';

class DioFactory {
  DioFactory._();

  static final Dio dio = _initDio();

  static Dio _initDio() {
    final dioInstance = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
        // 4xx are returned (not thrown) so 401/402/403/409/422 can be mapped to Failure.
        validateStatus: (status) =>
            status != null && status >= 200 && status < 500,
      ),
    );

    // 1. Serialize request models -> JSON; normalise empty/non-JSON error bodies.
    dioInstance.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.data != null) {
            options.data = _serializeData(options.data);
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          final status = response.statusCode ?? 0;
          if (status >= 400 && response.data is! Map) {
            response.data = {
              'success': false,
              'message': response.statusMessage,
            };
          }
          return handler.next(response);
        },
      ),
    );

    // 2. Logger (debug only), added once.
    if (kDebugMode) {
      dioInstance.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
        ),
      );
    }

    return dioInstance;
  }

  static Future<Dio> getDio() async {
    final token = await TokenStorage.read();

    if (token != null && token.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      dio.options.headers.remove('Authorization');
    }

    return dio;
  }

  static void setToken(String token) {
    dio.options.headers['Authorization'] = 'Bearer $token';
  }

  static void clearToken() {
    dio.options.headers.remove('Authorization');
  }

  /// Recursively converts request objects / Maps containing models to JSON.
  static dynamic _serializeData(dynamic data) {
    if (data == null) return null;

    if (data is Map) {
      return data.map((key, value) => MapEntry(key, _serializeData(value)));
    }
    if (data is List) {
      return data.map((e) => _serializeData(e)).toList();
    }
    try {
      final json = (data as dynamic).toJson();
      return _serializeData(json);
    } catch (_) {}

    return data;
  }
}
