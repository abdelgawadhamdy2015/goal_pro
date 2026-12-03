import 'package:dio/dio.dart';

import '../../auth/session_events.dart';
import '../../storage/token_storage.dart';
import '../api_constants.dart';

/// - Adds `Authorization: Bearer <token>` (read per request, never cached).
/// - 401 on an authenticated request => clear token + emit [SessionEvent.expired].
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._events);
  final SessionEvents _events;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.path != ApiConstants.token) {
      try {
        final token = await TokenStorage.read();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      } catch (_) {
        // Keystore hiccup: send unauthenticated; the server will answer 401.
      }
    }
    handler.next(options);
  }

  // validateStatus accepts < 500, so 401 arrives here and not in onError.
  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    // Only react if we actually sent a token; otherwise the pre-login locale
    // PATCH on the splash screen would bounce the user to /login.
    final sentToken =
        response.requestOptions.headers.containsKey('Authorization');
    if (response.statusCode == 401 && sentToken) {
      try {
        await TokenStorage.clear();
      } catch (_) {}
      _events.emit(SessionEvent.expired);
    }
    handler.next(response);
  }
}
