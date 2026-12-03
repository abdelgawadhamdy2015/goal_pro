import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/token_storage.dart';
import '../../data/models/staff_invite.dart';
import '../../domain/usecases/accept_staff_invite_usecase.dart';
import '../../domain/usecases/get_staff_invite_usecase.dart';
part 'staff_invite_event.dart';part 'staff_invite_state.dart';
enum InviteStatus { loading,ready,invalid,loadFailed,submitting,done }
class StaffInviteBloc extends Bloc<StaffInviteEvent,InviteState>{
 StaffInviteBloc({required this.getInvite,required this.acceptInvite,required this.token}):super(const InviteState()){on<InviteLoadRequested>(_load);on<InviteAccepted>(_accept);}
 final GetStaffInviteUseCase getInvite;final AcceptStaffInviteUseCase acceptInvite;final String token;
 Future<void> _load(InviteLoadRequested e,Emitter<InviteState> emit) async {emit(const InviteState());final r=await getInvite(token);switch(r){case Success(:final value):emit(InviteState(status:InviteStatus.ready,invite:value));case Err(:final failure):final transient=failure.type==FailureType.network||failure.type==FailureType.server;emit(InviteState(status:transient?InviteStatus.loadFailed:InviteStatus.invalid,failure:failure));}}
 Future<void> _accept(InviteAccepted e,Emitter<InviteState> emit) async {if(state.status!=InviteStatus.ready)return;emit(state.copyWith(status:InviteStatus.submitting,clearFailure:true));final r=await acceptInvite(token,password:e.password,confirmation:e.confirmation);switch(r){case Success(:final value):if(value.isNotEmpty){try{await TokenStorage.write(value);}catch(_){emit(state.copyWith(status:InviteStatus.ready,failure:const Failure(type:FailureType.unknown)));return;}}emit(state.copyWith(status:InviteStatus.done,signedIn:value.isNotEmpty));case Err(:final failure):emit(state.copyWith(status:InviteStatus.ready,failure:failure));}}
}