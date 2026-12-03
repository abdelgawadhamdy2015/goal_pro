import 'package:dio/dio.dart';

import '../../../../core/error/api_exception.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/dio_error_mapper.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/app_locale.dart';
import '../../domain/repositories/locale_repository.dart';
import '../datasources/locale_remote_datasource.dart';

class LocaleRepositoryImpl implements LocaleRepository {
  const LocaleRepositoryImpl(this._remote);
  final LocaleRemoteDataSource _remote;

  @override
  Future<Result<void>> syncLocale(AppLocale locale) async {
    try {
      await _remote.updateLocale(locale.code);
      return const Success<void>(null);
    } on ApiException catch (e) {
      return Err<void>(e.failure); // 401 / 402 / 403 / 409 / 422
    } on DioException catch (e) {
      return Err<void>(mapDioException(e)); // timeouts, no internet, 5xx
    } catch (_) {
      return const Err<void>(Failure(type: FailureType.unknown));
    }
  }
}
