enum AppLocale {
  en('en'),
  ar('ar');

  const AppLocale(this.code);
  final String code;

  bool get isRtl => this == AppLocale.ar;

  static AppLocale fromCode(String code) =>
      AppLocale.values.firstWhere((l) => l.code == code, orElse: () => AppLocale.en);
}
