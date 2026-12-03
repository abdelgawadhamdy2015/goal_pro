import '../../../core/network/api_service.dart';
import '../../../core/network/response_guard.dart';
import '../../../core/network/safe_call.dart';
import '../../../core/result/result.dart';
import 'models/accept_invite_request.dart';
import 'models/login_request.dart';
import 'models/me_response.dart';
import 'models/otp_send_request.dart';
import 'models/register_request.dart';
import 'models/staff_invite.dart';

class AuthRepository {
  const AuthRepository(this._api);
  final ApiService _api;

  /// POST /api/v1/auth/token -> Sanctum token string.
  Future<Result<String>> login({
    required String phone,
    required String password,
  }) => safeCall(() async {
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

  /// POST /api/v1/auth/otp/send
  Future<Result<void>> sendOtp(String phone) => safeCall<void>(() async {
    final res = await _api.sendOtp(OtpSendRequest(phone: phone));
    res.ensureSuccess();
  });

  /// POST /api/v1/auth/register -> Sanctum token string.
  Future<Result<String>> register(RegisterRequest request) =>
      safeCall(() async {
        final res = await _api.register(request);
        final token = res.ensureSuccess().data?.token;
        if (token == null || token.isEmpty) {
          throw StateError('Token missing in response');
        }
        return token;
      });

  /// GET /api/v1/staff-invites/{token}
  Future<Result<StaffInvite>> fetchStaffInvite(String token) =>
      safeCall(() async {
        final res = await _api.getStaffInvite(token);
        final invite = res.ensureSuccess().data;
        if (invite == null) throw StateError('Empty invite response');
        return invite;
      });

  /// POST /api/v1/staff-invites/{token}/accept
  /// Returns a Sanctum token, or '' when the API doesn't sign the user in.
  Future<Result<String>> acceptStaffInvite(
    String token, {
    required String password,
    required String confirmation,
  }) => safeCall(() async {
    final res = await _api.acceptStaffInvite(
      token,
      AcceptInviteRequest(
        password: password,
        passwordConfirmation: confirmation,
      ),
    );
    return res.ensureSuccess().data?.token ?? '';
  });
}
