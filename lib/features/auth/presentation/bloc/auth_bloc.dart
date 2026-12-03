import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/token_storage.dart';
import '../../data/models/me_response.dart';
import '../../domain/usecases/get_me_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required LoginUseCase login, required GetMeUseCase getMe})
    : _login = login,
      _getMe = getMe,
      super(const AuthState()) {
    on<AuthBootstrapRequested>((e, emit) => _hydrate(emit, readToken: true));
    on<AuthLoginRequested>(_loginUser);
    on<AuthRefreshRequested>((e, emit) => _hydrate(emit));
    on<AuthLogoutRequested>(_logout);
  }
  final LoginUseCase _login;
  final GetMeUseCase _getMe;
  Future<void> _loginUser(AuthLoginRequested e, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading, clearFailure: true));
    final r = await _login(phone: e.phone.trim(), password: e.password);
    switch (r) {
      case Err(:final failure):
        emit(
          state.copyWith(status: AuthStatus.unauthenticated, failure: failure),
        );
      case Success(:final value):
        try {
          await TokenStorage.write(value);
        } catch (_) {
          emit(
            state.copyWith(
              status: AuthStatus.unauthenticated,
              failure: const Failure(type: FailureType.unknown),
            ),
          );
          return;
        }
        await _hydrate(emit);
    }
  }

  Future<void> _hydrate(
    Emitter<AuthState> emit, {
    bool readToken = false,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading, clearFailure: true));
    if (readToken) {
      String? t;
      try {
        t = await TokenStorage.read();
      } catch (_) {}
      if (t == null || t.isEmpty) {
        emit(const AuthState(status: AuthStatus.unauthenticated));
        return;
      }
    }
    final r = await _getMe();
    switch (r) {
      case Success(:final value):
        log(
          'AuthBloc: hydrated with user ${value.user.id} (${value.user.role})',
        );
        emit(AuthState(status: AuthStatus.authenticated, me: value));
      case Err(:final failure):
        if (failure.type == FailureType.unauthorized) {
          try {
            await TokenStorage.clear();
          } catch (_) {}
          emit(const AuthState(status: AuthStatus.unauthenticated));
        } else {
          emit(state.copyWith(status: AuthStatus.failure, failure: failure));
        }
    }
  }

  Future<void> _logout(AuthLogoutRequested e, Emitter<AuthState> emit) async {
    try {
      await TokenStorage.clear();
    } catch (_) {}
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
