import 'package:flutter/foundation.dart';

import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_repository.dart';
import '../data/models/me_response.dart';

enum MeStatus { unknown, loading, authenticated, unauthenticated, failed }

/// Session + profile store. A [ChangeNotifier] so GoRouter can use it directly
/// as `refreshListenable`.
class MeNotifier extends ChangeNotifier {
  MeNotifier(this._repo);
  final AuthRepository _repo;

  MeStatus _status = MeStatus.unknown;
  MeResponse? _me;
  Failure? _failure;

  MeStatus get status => _status;
  Failure? get failure => _failure;
  bool get isAuthenticated => _status == MeStatus.authenticated;

  MeUser? get user => _me?.user;
  List<AcademyMembership> get memberships => _me?.memberships ?? const [];
  List<String> get permissions => _me?.permissions ?? const [];
  List<LinkedChild> get children => _me?.children ?? const [];

  bool can(String permission) => permissions.contains(permission);
  bool hasRole(String role) => user?.role == role;

  void _set(MeStatus s) {
    _status = s;
    notifyListeners();
  }

  /// App start: no token => unauthenticated, otherwise hydrate from /me.
  Future<void> bootstrap() async {
    if (_status == MeStatus.loading) return;
    _failure = null;
    _set(MeStatus.loading);

    String? token;
    try {
      token = await TokenStorage.read();
    } catch (_) {}
    if (token == null || token.isEmpty) {
      clear();
      return;
    }
    await hydrate();
  }

  /// Refreshes user, memberships, permissions and children from GET /me.
  Future<void> hydrate() async {
    final result = await _repo.fetchMe();
    switch (result) {
      case Success(:final value):
        _me = value;
        _failure = null;
        _set(MeStatus.authenticated);
      case Err(:final failure):
        if (failure.type == FailureType.unauthorized) {
          try {
            await TokenStorage.clear();
          } catch (_) {}
          clear();
        } else if (_me == null) {
          _failure = failure;
          _set(MeStatus.failed); // boot screen shows retry
        } else {
          _failure = failure; // keep the session on a transient refresh error
          notifyListeners();
        }
    }
  }

  /// Returns null on success, otherwise the [Failure] (map 422 onto fields).
  Future<Failure?> login({
    required String phone,
    required String password,
  }) async {
    final auth = await _repo.login(phone: phone, password: password);
    switch (auth) {
      case Err(:final failure):
        return failure;
      case Success(:final value):
        await TokenStorage.write(value);
    }

    final me = await _repo.fetchMe();
    switch (me) {
      case Success(:final value):
        _me = value;
        _failure = null;
        _set(MeStatus.authenticated); // router redirects /login -> /home
        return null;
      case Err(:final failure):
        try {
          await TokenStorage.clear();
        } catch (_) {}
        return failure;
    }
  }

  Future<void> logout() async {
    try {
      await TokenStorage.clear();
    } catch (_) {}
    clear();
  }

  /// Drops in-memory session (token already cleared by the caller).
  void clear() {
    _me = null;
    _failure = null;
    _set(MeStatus.unauthenticated);
  }
}
