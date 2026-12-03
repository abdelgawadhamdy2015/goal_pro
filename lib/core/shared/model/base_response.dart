/// Generic API envelope: { success, message, data, errors }.
/// Tolerant parsing so 4xx bodies never crash deserialization.
class BaseResponse<T> {
  const BaseResponse({
    this.success,
    this.message,
    this.data,
    this.errors = const {},
  });

  final bool? success;
  final String? message;
  final T? data;

  /// 422 field-level errors: { "phone": ["Invalid number"] }
  final Map<String, List<String>> errors;

  factory BaseResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) {
    final raw = json['data'];
    return BaseResponse<T>(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: raw == null ? null : fromJsonT(raw),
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
