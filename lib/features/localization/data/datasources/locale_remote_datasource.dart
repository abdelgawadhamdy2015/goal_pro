import '../../../../core/network/api_service.dart';
import '../../../../core/network/response_guard.dart';
import '../models/update_locale_request.dart';

abstract interface class LocaleRemoteDataSource {
  Future<void> updateLocale(String code);
}

class LocaleRemoteDataSourceImpl implements LocaleRemoteDataSource {
  const LocaleRemoteDataSourceImpl(this._api);
  final ApiService _api;

  @override
  Future<void> updateLocale(String code) async {
    final res = await _api.updateMe(UpdateLocaleRequest(locale: code));
    res.ensureSuccess();
  }
}
