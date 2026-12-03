import 'package:dio/dio.dart';
import '../../../core/error/api_exception.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/api_service.dart';
import '../../../core/network/dio_error_mapper.dart';
import '../../../core/network/response_guard.dart';
import '../../../core/network/safe_call.dart';
import '../../../core/result/result.dart';
import '../domain/repositories/auth_repository_contract.dart';
import 'models/accept_invite_request.dart';
import 'models/login_request.dart';
import 'models/me_response.dart';
import 'models/otp_send_request.dart';
import 'models/register_request.dart';
import 'models/staff_invite.dart';
class AuthRepository implements AuthRepositoryContract {
 const AuthRepository(this._api); final ApiService _api;
 @override Future<Result<String>> login({required String phone,required String password})=>safeCall(() async {final r=await _api.createToken(LoginRequest(phone:phone,password:password));final t=r.ensureSuccess().data?.token;if(t==null||t.isEmpty)throw StateError('Token missing');return t;});
 @override Future<Result<MeResponse>> fetchMe()=>safeCall(() async {final r=await _api.getMe();final v=r.ensureSuccess().data;if(v==null)throw StateError('Empty /me response');return v;});
 @override Future<Result<void>> sendOtp(String phone)=>safeCall<void>(() async { (await _api.sendOtp(OtpSendRequest(phone:phone))).ensureSuccess();});
 @override Future<Result<String>> register(RegisterRequest request)=>safeCall(() async {final r=await _api.register(request);final t=r.ensureSuccess().data?.token;if(t==null||t.isEmpty)throw StateError('Token missing');return t;});
 @override Future<Result<StaffInvite>> fetchStaffInvite(String token)=>safeCall(() async {final r=await _api.getStaffInvite(token);final v=r.ensureSuccess().data;if(v==null)throw StateError('Empty invite');return v;});
 @override Future<Result<String>> acceptStaffInvite(String token,{required String password,required String confirmation})=>safeCall(() async {final r=await _api.acceptStaffInvite(token,AcceptInviteRequest(password:password,passwordConfirmation:confirmation));return r.ensureSuccess().data?.token??'';});
}