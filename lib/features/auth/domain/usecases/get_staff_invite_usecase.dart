import '../../../../core/result/result.dart';
import '../../data/models/staff_invite.dart';
import '../repositories/auth_repository_contract.dart';
class GetStaffInviteUseCase {const GetStaffInviteUseCase(this.repository);final AuthRepositoryContract repository;Future<Result<StaffInvite>> call(String token)=>repository.fetchStaffInvite(token);}