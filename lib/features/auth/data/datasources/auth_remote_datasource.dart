import '../../../../core/network/api_service.dart';
import '../../../../core/network/response_guard.dart';
import '../models/accept_invite_request.dart';
import '../models/login_request.dart';
import '../models/me_response.dart';
import '../models/otp_send_request.dart';
import '../models/register_request.dart';
import '../models/staff_invite.dart';

/// Owns HTTP/API response parsing for the authentication feature.
class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._api);
  final ApiService _api;

  Future<String> login(String phone, String password) async {
    final response = await _api.createToken(LoginRequest(phone: phone, password: password));
    final token = response.ensureSuccess().data?.token;
    if (token == null || token.isEmpty) throw StateError('Token missing in response');
    return token;
  }

  Future<MeResponse> fetchMe() async {
    final response = await _api.getMe();
    final me = response.ensureSuccess().data;
    if (me == null) throw StateError('Empty /me response');
    return me;
  }

  Future<void> sendOtp(String phone) async {
    (await _api.sendOtp(OtpSendRequest(phone: phone))).ensureSuccess();
  }

  Future<String> register(RegisterRequest request) async {
    final response = await _api.register(request);
    final token = response.ensureSuccess().data?.token;
    if (token == null || token.isEmpty) throw StateError('Token missing in response');
    return token;
  }

  Future<StaffInvite> fetchStaffInvite(String token) async {
    final response = await _api.getStaffInvite(token);
    final invite = response.ensureSuccess().data;
    if (invite == null) throw StateError('Empty staff invite response');
    return invite;
  }

  Future<String> acceptStaffInvite(String token, {required String password, required String confirmation}) async {
    final response = await _api.acceptStaffInvite(
      token,
      AcceptInviteRequest(password: password, passwordConfirmation: confirmation),
    );
    return response.ensureSuccess().data?.token ?? '';
  }
}