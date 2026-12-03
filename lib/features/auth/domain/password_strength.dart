enum StrengthLevel { empty, weak, fair, good, strong }

/// Four criteria => four bars: length, casing, number, and
/// (match with confirmation when [confirm] is given, otherwise a symbol).
class PasswordStrength {
  const PasswordStrength({
    required this.isEmpty,
    required this.hasLength,
    required this.hasCasing,
    required this.hasNumber,
    required this.hasExtra,
  });

  factory PasswordStrength.evaluate(String p, {String? confirm}) {
    return PasswordStrength(
      isEmpty: p.isEmpty,
      hasLength: p.length >= 8,
      hasCasing: p.contains(RegExp(r'[a-z]')) && p.contains(RegExp(r'[A-Z]')),
      hasNumber: p.contains(RegExp(r'\d')),
      hasExtra: confirm == null
          ? p.contains(RegExp(r'[^A-Za-z0-9]'))
          : (p.isNotEmpty && p == confirm),
    );
  }

  final bool isEmpty;
  final bool hasLength;
  final bool hasCasing;
  final bool hasNumber;
  final bool hasExtra;

  int get score =>
      [hasLength, hasCasing, hasNumber, hasExtra].where((e) => e).length;

  /// Filled bars (0 only when empty, otherwise at least 1).
  int get bars => isEmpty ? 0 : (score < 1 ? 1 : score);

  StrengthLevel get level {
    if (isEmpty) return StrengthLevel.empty;
    return switch (score) {
      0 || 1 => StrengthLevel.weak,
      2 => StrengthLevel.fair,
      3 => StrengthLevel.good,
      _ => StrengthLevel.strong,
    };
  }

  /// Minimum bar to submit: 8+ chars, mixed case, a number.
  bool get isAcceptable => hasLength && hasCasing && hasNumber;
}
