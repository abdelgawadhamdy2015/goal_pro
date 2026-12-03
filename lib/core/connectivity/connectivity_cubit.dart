import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// state == true  -> online, false -> offline.
/// Note: connectivity_plus reports the network interface, not real internet
/// reachability. Dio's network Failure still covers the "Wi-Fi without
/// internet" case.
class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity(),
        super(true) {
    _sub = _connectivity.onConnectivityChanged.listen(_update);
    _connectivity.checkConnectivity().then(_update);
  }

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  void _update(List<ConnectivityResult> results) {
    emit(results.any((r) => r != ConnectivityResult.none));
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
