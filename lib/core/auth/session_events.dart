import 'dart:async';

enum SessionEvent { expired, parentPlusRequired }

/// Bridge between the network layer (interceptors) and the UI/router.
class SessionEvents {
  final _controller = StreamController<SessionEvent>.broadcast();

  Stream<SessionEvent> get stream => _controller.stream;

  void emit(SessionEvent event) {
    if (!_controller.isClosed) _controller.add(event);
  }

  void dispose() => _controller.close();
}
