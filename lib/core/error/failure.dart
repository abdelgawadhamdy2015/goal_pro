import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

enum FailureType {
  unauthorized, // 401
  paymentRequired, // 402
  parentPlusRequired, // 402 + code PARENT_PLUS_REQUIRED
  forbidden, // 403
  conflict, // 409
  validation, // 422
  rateLimited, // 429
  network,
  server,
  unknown,
}

class Failure extends Equatable {
  const Failure({
    required this.type,
    this.statusCode,
    this.message,
    this.errorCode,
    this.fieldErrors = const {},
  });

  factory Failure.fromStatus(
    int? code, {
    String? message,
    String? errorCode,
    Map<String, List<String>> fieldErrors = const {},
  }) {
    final type = switch (code) {
      401 => FailureType.unauthorized,
      402 =>
        errorCode == parentPlusCode
            ? FailureType.parentPlusRequired
            : FailureType.paymentRequired,
      403 => FailureType.forbidden,
      409 => FailureType.conflict,
      422 => FailureType.validation,
      429 => FailureType.rateLimited,
      final int c when c >= 500 => FailureType.server,
      _ => FailureType.unknown,
    };
    return Failure(
      type: type,
      statusCode: code,
      message: message,
      errorCode: errorCode,
      fieldErrors: fieldErrors,
    );
  }

  static const parentPlusCode = 'PARENT_PLUS_REQUIRED';

  final FailureType type;
  final int? statusCode;
  final String? message;

  /// Machine code from the error envelope, e.g. PARENT_PLUS_REQUIRED.
  final String? errorCode;
  final Map<String, List<String>> fieldErrors;

  bool get hasFieldErrors => fieldErrors.isNotEmpty;

  /// First server error for a form field (422), or null.
  /// Usage: GoalProInput(errorText: failure?.fieldError('phone'))
  String? fieldError(String key) {
    final list = fieldErrors[key];
    return (list == null || list.isEmpty) ? null : list.first;
  }

  String get l10nKey => 'errors.${type.name}';

  /// Localized, user-facing message (EN / AR).
  String get localizedMessage => l10nKey.tr();

  @override
  List<Object?> get props => [
    type,
    statusCode,
    message,
    errorCode,
    fieldErrors,
  ];
}
