part of 'locale_bloc.dart';

enum SyncStatus { idle, syncing, synced, failed }

final class LocaleState extends Equatable {
  const LocaleState({
    this.locale = AppLocale.en,
    this.syncStatus = SyncStatus.idle,
    this.failure,
  });

  final AppLocale locale;
  final SyncStatus syncStatus;
  final Failure? failure;

  LocaleState copyWith({
    AppLocale? locale,
    SyncStatus? syncStatus,
    Failure? failure,
    bool clearFailure = false,
  }) =>
      LocaleState(
        locale: locale ?? this.locale,
        syncStatus: syncStatus ?? this.syncStatus,
        failure: clearFailure ? null : (failure ?? this.failure),
      );

  @override
  List<Object?> get props => [locale, syncStatus, failure];
}
