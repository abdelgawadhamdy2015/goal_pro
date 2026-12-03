class UpdateLocaleRequest {
  const UpdateLocaleRequest({required this.locale});

  /// "ar" | "en"
  final String locale;

  Map<String, dynamic> toJson() => {'locale': locale};
}
