import '../../../../core/result/result.dart';
import '../../data/models/me_response.dart';
import '../repositories/auth_repository_contract.dart';
class GetMeUseCase { const GetMeUseCase(this.repository); final AuthRepositoryContract repository; Future<Result<MeResponse>> call()=>repository.fetchMe(); }