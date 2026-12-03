import '../../../../core/result/result.dart';
import '../../data/models/me_response.dart';
import '../../data/models/register_request.dart';
import '../../data/models/staff_invite.dart';
abstract interface class AuthRepositoryContract {
 Future<Result<String>> login({required String phone,required String password});
 Future<Result<MeResponse>> fetchMe();
 Future<Result<void>> sendOtp(String phone);
 Future<Result<String>> register(RegisterRequest request);
 Future<Result<StaffInvite>> fetchStaffInvite(String token);
 Future<Result<String>> acceptStaffInvite(String token,{required String password,required String confirmation});
}