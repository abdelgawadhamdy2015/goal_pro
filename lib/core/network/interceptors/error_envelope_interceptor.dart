import 'package:dio/dio.dart';

import '../../auth/session_events.dart';
import '../../error/failure.dart';

/// 402 + code PARENT_PLUS_REQUIRED => ask the router to show the paywall.
/// The response still flows on to the caller as a typed Failure.
class ErrorEnvelopeInterceptor extends Interceptor {
  ErrorEnvelopeInterceptor(this._events);
  final SessionEvents _events;

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.statusCode == 402) {
      final data = response.data;
      final code = data is Map ? data['code'] : null;
      if (code == Failure.parentPlusCode) {
        _events.emit(SessionEvent.parentPlusRequired);
      }
    }
    handler.next(response);
  }
}
