part of 'locale_bloc.dart';

sealed class LocaleEvent extends Equatable {
  const LocaleEvent();
  @override
  List<Object?> get props => [];
}

/// Seeds the bloc from the locale easy_localization resolved at startup (no API call).
final class LocaleInitialized extends LocaleEvent {
  const LocaleInitialized(this.locale);
  final AppLocale locale;
  @override
  List<Object?> get props => [locale];
}

/// User toggled language: update state and sync to backend.
final class LocaleChanged extends LocaleEvent {
  const LocaleChanged(this.locale);
  final AppLocale locale;
  @override
  List<Object?> get props => [locale];
}
