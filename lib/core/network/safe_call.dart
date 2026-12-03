import 'package:dio/dio.dart';

import '../error/api_exception.dart';
import '../error/failure.dart';
import '../result/result.dart';
import 'dio_error_mapper.dart';

/// Runs [body] and converts every failure mode into a typed [Err].
Future<Result<T>> safeCall<T>(Future<T> Function() body) async {
  try {
    return Success<T>(await body());
  } on ApiException catch (e) {
    return Err<T>(e.failure); // 401 / 402 / 403 / 409 / 422 / 429
  } on DioException catch (e) {
    return Err<T>(mapDioException(e)); // timeouts, no internet, 5xx
  } catch (_) {
    return Err<T>(const Failure(type: FailureType.unknown));
  }
}
