import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../domain/repositories/auth_repository_contract.dart';
import 'datasources/mock_auth_datasource.dart';
import 'models/me_response.dart';
import 'models/register_request.dart';
import 'models/staff_invite.dart';

class MockAuthRepository implements AuthRepositoryContract {
  MockAuthRepository(this.source);
  final MockAuthDataSource source;
  Future<Result<T>> _run<T>(Future<T> Function() fn) async {
    try {
      return Success<T>(await fn());
    } on MockAuthException catch (e) {
      final type = switch (e.code) {
        401 => FailureType.unauthorized,
        402 => FailureType.paymentRequired,
        403 => FailureType.forbidden,
        409 => FailureType.conflict,
        422 => FailureType.validation,
        429 => FailureType.rateLimited,
        _ => FailureType.unknown,
      };
      return Err<T>(
        Failure(type: type, statusCode: e.code, message: e.message),
      );
    } catch (_) {
      return Err<T>(Failure(type: FailureType.unknown));
    }
  }

  @override
  Future<Result<String>> login({
    required String phone,
    required String password,
  }) => _run(() => source.login(phone, password));
  @override
  Future<Result<MeResponse>> fetchMe() => _run(source.me);
  @override
  Future<Result<void>> sendOtp(String phone) =>
      _run(() => source.sendOtp(phone));
  @override
  Future<Result<String>> register(RegisterRequest request) =>
      _run(() => source.register(request));
  @override
  Future<Result<StaffInvite>> fetchStaffInvite(String token) =>
      _run(() => source.invite(token));
  @override
  Future<Result<String>> acceptStaffInvite(
    String token, {
    required String password,
    required String confirmation,
  }) => _run(() => source.accept(token, password, confirmation));
}
