import '../../../../core/result/result.dart';
import '../repositories/auth_repository_contract.dart';
class SendOtpUseCase { const SendOtpUseCase(this.repository); final AuthRepositoryContract repository; Future<Result<void>> call(String phone)=>repository.sendOtp(phone); }