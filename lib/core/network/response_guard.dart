import 'package:retrofit/retrofit.dart';

import '../error/api_exception.dart';
import '../error/failure.dart';
import '../shared/model/base_response.dart';

extension EnsureSuccess<T> on HttpResponse<BaseResponse<T>> {
  /// Returns the envelope for 2xx, otherwise throws [ApiException]
  /// (401/402/403/409/422/429 -> typed [Failure]).
  BaseResponse<T> ensureSuccess() {
    final status = response.statusCode;
    if (status != null && status >= 200 && status < 300) return data;
    throw ApiException(
      Failure.fromStatus(
        status,
        message: data.message,
        errorCode: data.code,
        fieldErrors: data.errors,
      ),
    );
  }
}
