import 'package:dio/dio.dart' hide Headers;
import 'package:retrofit/retrofit.dart';

import '../../features/auth/data/models/accept_invite_request.dart';
import '../../features/auth/data/models/login_request.dart';
import '../../features/auth/data/models/me_response.dart';
import '../../features/auth/data/models/otp_send_request.dart';
import '../../features/auth/data/models/register_request.dart';
import '../../features/auth/data/models/staff_invite.dart';
import '../../features/auth/data/models/token_response.dart';
import '../../features/localization/data/models/update_locale_request.dart';
import '../shared/model/base_response.dart';
import 'api_constants.dart';

part 'api_service.g.dart';

// No baseUrl here: it comes from BaseOptions (AppEnv) so flavors work.
@RestApi()
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  /// PATCH /api/v1/me { locale: "ar" | "en" }
  @PATCH(ApiConstants.me)
  Future<HttpResponse<BaseResponse<dynamic>>> updateMe(
    @Body() UpdateLocaleRequest request,
  );

  /// POST /api/v1/auth/token  -> Sanctum plain-text token
  @POST(ApiConstants.token)
  Future<HttpResponse<BaseResponse<TokenResponse>>> createToken(
    @Body() LoginRequest request,
  );

  /// GET /api/v1/me -> user, academy memberships, permissions, children
  @GET(ApiConstants.me)
  Future<HttpResponse<BaseResponse<MeResponse>>> getMe();

  /// POST /api/v1/auth/otp/send { phone, purpose: "signup" }
  @POST(ApiConstants.otpSend)
  Future<HttpResponse<BaseResponse<dynamic>>> sendOtp(
    @Body() OtpSendRequest request,
  );

  /// POST /api/v1/auth/register { name, phone, otp, password, locale }
  @POST(ApiConstants.register)
  Future<HttpResponse<BaseResponse<TokenResponse>>> register(
    @Body() RegisterRequest request,
  );

  /// GET /api/v1/staff-invites/{token}
  @GET(ApiConstants.staffInvite)
  Future<HttpResponse<BaseResponse<StaffInvite>>> getStaffInvite(
    @Path('token') String token,
  );

  /// POST /api/v1/staff-invites/{token}/accept
  @POST(ApiConstants.staffInviteAccept)
  Future<HttpResponse<BaseResponse<TokenResponse>>> acceptStaffInvite(
    @Path('token') String token,
    @Body() AcceptInviteRequest request,
  );
}
