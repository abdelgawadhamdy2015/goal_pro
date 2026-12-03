import '../../../core/network/api_service.dart';
import '../../../core/network/response_guard.dart';
import '../../../core/network/safe_call.dart';
import '../../../core/result/result.dart';
import 'models/login_request.dart';
import 'models/me_response.dart';

class AuthRepository {
  const AuthRepository(this._api);
  final ApiService _api;

  /// POST /api/v1/auth/token -> Sanctum token string.
  Future<Result<String>> login({
    required String phone,
    required String password,
  }) =>
      safeCall(() async {
        final res = await _api.createToken(
          LoginRequest(phone: phone, password: password),
        );
        final token = res.ensureSuccess().data?.token;
        if (token == null || token.isEmpty) {
          throw StateError('Token missing in response');
        }
        return token;
      });

  /// GET /api/v1/me
  Future<Result<MeResponse>> fetchMe() => safeCall(() async {
        final res = await _api.getMe();
        final me = res.ensureSuccess().data;
        if (me == null) throw StateError('Empty /me response');
        return me;
      });
}
