import '../../../../core/result/result.dart';
import '../repositories/auth_repository_contract.dart';

class LoginUseCase {
  const LoginUseCase(this.repository);
  final AuthRepositoryContract repository;
  Future<Result<String>> call({
    required String phone,
    required String password,
  }) => repository.login(phone: phone, password: password);
}
