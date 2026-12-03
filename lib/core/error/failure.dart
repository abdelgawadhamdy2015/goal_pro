import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

enum FailureType {
  unauthorized, // 401
  paymentRequired, // 402
  forbidden, // 403
  conflict, // 409
  validation, // 422
  network,
  server,
  unknown,
}

class Failure extends Equatable {
  const Failure({
    required this.type,
    this.statusCode,
    this.message,
    this.fieldErrors = const {},
  });

  factory Failure.fromStatus(
    int? code, {
    String? message,
    Map<String, List<String>> fieldErrors = const {},
  }) {
    final type = switch (code) {
      401 => FailureType.unauthorized,
      402 => FailureType.paymentRequired,
      403 => FailureType.forbidden,
      409 => FailureType.conflict,
      422 => FailureType.validation,
      final int c when c >= 500 => FailureType.server,
      _ => FailureType.unknown,
    };
    return Failure(
      type: type,
      statusCode: code,
      message: message,
      fieldErrors: fieldErrors,
    );
  }

  final FailureType type;
  final int? statusCode;
  final String? message;
  final Map<String, List<String>> fieldErrors;

  String get l10nKey => 'errors.${type.name}';

  /// Localized, user-facing message (EN / AR).
  String get localizedMessage => l10nKey.tr();

  @override
  List<Object?> get props => [type, statusCode, message, fieldErrors];
}
