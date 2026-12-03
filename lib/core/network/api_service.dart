import 'package:dio/dio.dart' hide Headers;
import 'package:retrofit/retrofit.dart';

import '../../features/localization/data/models/update_locale_request.dart';
import '../shared/model/base_response.dart';
import 'api_constants.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  /// PATCH /api/v1/me { locale: "ar" | "en" }
  /// HttpResponse exposes the status code so 401/402/403/409/422 can be mapped.
  @PATCH(ApiConstants.me)
  Future<HttpResponse<BaseResponse<dynamic>>> updateMe(
    @Body() UpdateLocaleRequest request,
  );
}
