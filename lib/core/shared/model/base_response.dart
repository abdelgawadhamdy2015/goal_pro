/// Generic API envelope: { success, message, code, data, errors }.
/// Tolerant parsing so 4xx bodies never crash deserialization.
class BaseResponse<T> {
  const BaseResponse({
    this.success,
    this.message,
    this.code,
    this.data,
    this.errors = const {},
  });

  final bool? success;
  final String? message;

  /// Machine error code, e.g. "PARENT_PLUS_REQUIRED".
  /// TODO: confirm key name against /docs/api.json.
  final String? code;
  final T? data;

  /// 422 field-level errors: { "phone": ["Invalid number"] }
  final Map<String, List<String>> errors;

  factory BaseResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) {
    final raw = json['data'];
    final failed = json['success'] == false;
    return BaseResponse<T>(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      code: json['code'] is String ? json['code'] as String : null,
      // Never try to build a model out of an error body's "data".
      data: (raw == null || failed) ? null : fromJsonT(raw),
      errors: _parseErrors(json['errors']),
    );
  }

  static Map<String, List<String>> _parseErrors(Object? raw) {
    if (raw is! Map) return const {};
    return raw.map(
      (k, v) => MapEntry(
        k.toString(),
        v is List ? v.map((e) => e.toString()).toList() : [v.toString()],
      ),
    );
  }
}
