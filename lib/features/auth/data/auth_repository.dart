import '../../../core/network/safe_call.dart';
import '../../../core/result/result.dart';
import '../domain/repositories/auth_repository_contract.dart';
import 'datasources/auth_remote_datasource.dart';
import 'models/me_response.dart';
import 'models/register_request.dart';
import 'models/staff_invite.dart';

/// Converts data-source exceptions into the Result contract consumed by use cases.
class AuthRepository implements AuthRepositoryContract {
  const AuthRepository(this._remote);
  final AuthRemoteDataSource _remote;

  @override
  Future<Result<String>> login({
    required String phone,
    required String password,
  }) => safeCall(() => _remote.login(phone, password));

  @override
  Future<Result<MeResponse>> fetchMe() => safeCall(_remote.fetchMe);

  @override
  Future<Result<void>> sendOtp(String phone) =>
      safeCall(() => _remote.sendOtp(phone));

  @override
  Future<Result<String>> register(RegisterRequest request) =>
      safeCall(() => _remote.register(request));

  @override
  Future<Result<StaffInvite>> fetchStaffInvite(String token) =>
      safeCall(() => _remote.fetchStaffInvite(token));

  @override
  Future<Result<String>> acceptStaffInvite(
    String token, {
    required String password,
    required String confirmation,
  }) => safeCall(
    () => _remote.acceptStaffInvite(
      token,
      password: password,
      confirmation: confirmation,
    ),
  );
}
