import 'package:dio/dio.dart' hide Headers;
import 'package:retrofit/retrofit.dart';

import '../../features/auth/data/models/login_request.dart';
import '../../features/auth/data/models/me_response.dart';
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
}
