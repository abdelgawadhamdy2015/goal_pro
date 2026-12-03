import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/app_locale.dart';
import '../../domain/usecases/sync_locale.dart';

part 'locale_event.dart';
part 'locale_state.dart';

class LocaleBloc extends Bloc<LocaleEvent, LocaleState> {
  LocaleBloc(this._syncLocale) : super(const LocaleState()) {
    on<LocaleInitialized>((e, emit) => emit(state.copyWith(locale: e.locale)));
    // restartable(): rapid EN <-> AR toggling cancels the stale request.
    on<LocaleChanged>(_onChanged, transformer: restartable());
  }

  final SyncLocale _syncLocale;

  Future<void> _onChanged(LocaleChanged event, Emitter<LocaleState> emit) async {
    // UI direction/font switch immediately; backend sync is best-effort.
    emit(state.copyWith(
      locale: event.locale,
      syncStatus: SyncStatus.syncing,
      clearFailure: true,
    ));

    final result = await _syncLocale(event.locale);
    switch (result) {
      case Success():
        emit(state.copyWith(syncStatus: SyncStatus.synced));
      case Err(:final failure):
        emit(state.copyWith(syncStatus: SyncStatus.failed, failure: failure));
    }
  }
}
