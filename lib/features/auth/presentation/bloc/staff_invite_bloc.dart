import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/token_storage.dart';
import '../../data/auth_repository.dart';
import '../../data/models/staff_invite.dart';

/// loading -> ready | invalid (404/410/...) | loadFailed (network/5xx)
/// ready -> submitting -> done | ready(+failure)
enum InviteStatus { loading, ready, invalid, loadFailed, submitting, done }

final class InviteState extends Equatable {
  const InviteState({
    this.status = InviteStatus.loading,
    this.invite,
    this.failure,
    this.signedIn = false,
  });

  final InviteStatus status;
  final StaffInvite? invite;
  final Failure? failure;

  /// true when accept returned a token (user is signed in).
  final bool signedIn;

  InviteState copyWith({
    InviteStatus? status,
    StaffInvite? invite,
    Failure? failure,
    bool? signedIn,
    bool clearFailure = false,
  }) => InviteState(
    status: status ?? this.status,
    invite: invite ?? this.invite,
    failure: clearFailure ? null : (failure ?? this.failure),
    signedIn: signedIn ?? this.signedIn,
  );

  bool get done => status == InviteStatus.done;

  @override
  List<Object?> get props => [status, invite, failure, signedIn];
}

class StaffInviteCubit extends Cubit<InviteState> {
  StaffInviteCubit(this._repo, this.token) : super(const InviteState());

  final AuthRepository _repo;
  final String token;

  Future<void> load() async {
    emit(const InviteState());
    final r = await _repo.fetchStaffInvite(token);
    if (isClosed) return;
    switch (r) {
      case Success(:final value):
        emit(InviteState(status: InviteStatus.ready, invite: value));
      case Err(:final failure):
        final transient =
            failure.type == FailureType.network ||
            failure.type == FailureType.server;
        emit(
          InviteState(
            status: transient ? InviteStatus.loadFailed : InviteStatus.invalid,
            failure: failure,
          ),
        );
    }
  }

  Future<void> accept({
    required String password,
    required String confirmation,
  }) async {
    if (state.status != InviteStatus.ready) return; // no double submit
    emit(state.copyWith(status: InviteStatus.submitting, clearFailure: true));
    final r = await _repo.acceptStaffInvite(
      token,
      password: password,
      confirmation: confirmation,
    );
    if (isClosed) return;
    switch (r) {
      case Success(:final value):
        if (value.isNotEmpty) {
          try {
            await TokenStorage.write(value);
          } catch (_) {
            emit(
              state.copyWith(
                status: InviteStatus.ready,
                failure: const Failure(type: FailureType.unknown),
              ),
            );
            return;
          }
        }
        emit(
          state.copyWith(status: InviteStatus.done, signedIn: value.isNotEmpty),
        );
      case Err(:final failure):
        emit(state.copyWith(status: InviteStatus.ready, failure: failure));
    }
  }
}
