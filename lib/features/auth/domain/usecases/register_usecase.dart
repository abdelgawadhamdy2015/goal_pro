import '../../../../core/result/result.dart';
import '../../data/models/register_request.dart';
import '../repositories/auth_repository_contract.dart';
class RegisterUseCase { const RegisterUseCase(this.repository); final AuthRepositoryContract repository; Future<Result<String>> call(RegisterRequest request)=>repository.register(request); }