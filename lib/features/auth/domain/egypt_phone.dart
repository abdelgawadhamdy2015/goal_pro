/// Egyptian mobile numbers: 010 / 011 / 012 / 015 + 8 digits.
/// Accepts `01012345678`, `+201012345678`, `201012345678`, with spaces/dashes.
abstract final class EgyptPhone {
  static final _re = RegExp(r'^(?:\+?20|0)?(1[0125]\d{8})$');

  static String _clean(String raw) => raw.replaceAll(RegExp(r'[\s\-()]'), '');

  static bool isValid(String raw) => _re.hasMatch(_clean(raw));

  /// E.164 form sent to the API (`+201012345678`), or null when invalid.
  static String? normalize(String raw) {
    final m = _re.firstMatch(_clean(raw));
    return m == null ? null : '+20${m.group(1)}';
  }

  /// `+201012345678` -> `+20 10 1234 5678` (falls back to the input).
  static String display(String raw) {
    final n = normalize(raw);
    if (n == null) return raw;
    final d = n.substring(3);
    return '+20 ${d.substring(0, 2)} ${d.substring(2, 6)} ${d.substring(6)}';
  }
}
