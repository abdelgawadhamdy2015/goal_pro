import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/token_storage.dart';
import '../../data/auth_repository.dart';
import '../../data/models/register_request.dart';

extension AuthFailureX on Failure {
  /// 409, or 422 carrying a `phone` field error => number already registered.
  bool get isDuplicatePhone =>
      type == FailureType.conflict ||
      (type == FailureType.validation && fieldError('phone') != null);
}

class RegisterDraft {
  const RegisterDraft({
    required this.name,
    required this.phone,
    required this.password,
    required this.locale,
    this.academyName = '',
    this.city = '',
    this.playersRange = '',
  });

  final String name;
  final String phone; // E.164
  final String password;
  final String locale;

  // Collected by the form but NOT part of POST /auth/register (TD-04).
  // Kept here for the academy-creation step that follows sign-up.
  final String academyName;
  final String city;
  final String playersRange;
}

final class RegisterState extends Equatable {
  const RegisterState({
    this.sendingOtp = false,
    this.registering = false,
    this.otpSent = false,
    this.done = false,
    this.failure,
    this.otpFailure,
  });

  final bool sendingOtp;
  final bool registering;
  final bool otpSent;
  final bool done;

  /// Page-level failure (send-OTP step, duplicate phone).
  final Failure? failure;

  /// Failure shown inside the OTP sheet.
  final Failure? otpFailure;

  bool get busy => sendingOtp || registering;

  RegisterState copyWith({
    bool? sendingOtp,
    bool? registering,
    bool? otpSent,
    bool? done,
    Failure? failure,
    Failure? otpFailure,
    bool clearFailure = false,
    bool clearOtpFailure = false,
  }) => RegisterState(
    sendingOtp: sendingOtp ?? this.sendingOtp,
    registering: registering ?? this.registering,
    otpSent: otpSent ?? this.otpSent,
    done: done ?? this.done,
    failure: clearFailure ? null : (failure ?? this.failure),
    otpFailure: clearOtpFailure ? null : (otpFailure ?? this.otpFailure),
  );

  @override
  List<Object?> get props => [
    sendingOtp,
    registering,
    otpSent,
    done,
    failure,
    otpFailure,
  ];
}

/// Flow: form -> [start] (POST otp/send) -> OTP sheet -> [verify]
/// (POST register) -> token stored -> [done]. The UI then hydrates /me and
/// the router redirects to /home.
class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._repo) : super(const RegisterState());

  final AuthRepository _repo;
  RegisterDraft? _draft;
  RegisterDraft? get draft => _draft;

  Future<void> start(RegisterDraft draft) async {
    if (state.busy) return; // no double submit
    _draft = draft;
    emit(const RegisterState(sendingOtp: true));
    final r = await _repo.sendOtp(draft.phone);
    if (isClosed) return;
    switch (r) {
      case Success():
        emit(const RegisterState(otpSent: true));
      case Err(:final failure):
        emit(RegisterState(failure: failure));
    }
  }

  Future<void> resend() async {
    final d = _draft;
    if (d == null || state.busy) return;
    emit(state.copyWith(sendingOtp: true, clearOtpFailure: true));
    final r = await _repo.sendOtp(d.phone);
    if (isClosed) return;
    switch (r) {
      case Success():
        emit(state.copyWith(sendingOtp: false));
      case Err(:final failure):
        emit(state.copyWith(sendingOtp: false, otpFailure: failure));
    }
  }

  Future<void> verify(String otp) async {
    final d = _draft;
    if (d == null || state.busy) return;
    emit(state.copyWith(registering: true, clearOtpFailure: true));
    final r = await _repo.register(
      RegisterRequest(
        name: d.name,
        phone: d.phone,
        otp: otp,
        password: d.password,
        locale: d.locale,
      ),
    );
    if (isClosed) return;
    switch (r) {
      case Success(:final value):
        try {
          await TokenStorage.write(value);
        } catch (_) {
          emit(
            state.copyWith(
              registering: false,
              otpFailure: const Failure(type: FailureType.unknown),
            ),
          );
          return;
        }
        emit(state.copyWith(registering: false, done: true));
      case Err(:final failure):
        if (failure.isDuplicatePhone) {
          // Closes the OTP sheet (otpSent -> false); page shows the alert.
          emit(RegisterState(failure: failure));
        } else {
          emit(state.copyWith(registering: false, otpFailure: failure));
        }
    }
  }

  void clearFailure() {
    if (state.failure != null) emit(state.copyWith(clearFailure: true));
  }
}
