import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/token_storage.dart';
import '../../data/models/register_request.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/send_otp_usecase.dart';
part 'register_event.dart'; part 'register_state.dart';
extension AuthFailureX on Failure {bool get isDuplicatePhone=>type==FailureType.conflict||(type==FailureType.validation&&fieldError('phone')!=null);}
class RegisterDraft {const RegisterDraft({required this.name,required this.phone,required this.password,required this.locale,this.academyName='',this.city='',this.playersRange=''});final String name,phone,password,locale,academyName,city,playersRange;}
class RegisterBloc extends Bloc<RegisterEvent,RegisterState>{
 RegisterBloc({required SendOtpUseCase sendOtp,required RegisterUseCase register}):_sendOtp=sendOtp,_register=register,super(const RegisterState()){
 on<RegisterStarted>(_start);on<RegisterOtpResent>(_resend);on<RegisterOtpSubmitted>(_verify);on<RegisterFailureCleared>((e,emit)=>emit(state.copyWith(clearFailure:true)));
 }
 final SendOtpUseCase _sendOtp;final RegisterUseCase _register;RegisterDraft? draft;
 Future<void> _start(RegisterStarted e,Emitter<RegisterState> emit) async {if(state.busy)return;draft=e.draft;emit(const RegisterState(sendingOtp:true));final r=await _sendOtp(e.draft.phone);if(emit.isDone)return;switch(r){case Success():emit(const RegisterState(otpSent:true));case Err(:final failure):emit(RegisterState(failure:failure));}}
 Future<void> _resend(RegisterOtpResent e,Emitter<RegisterState> emit) async {final d=draft;if(d==null||state.busy)return;emit(state.copyWith(sendingOtp:true,clearOtpFailure:true));final r=await _sendOtp(d.phone);if(emit.isDone)return;switch(r){case Success():emit(state.copyWith(sendingOtp:false));case Err(:final failure):emit(state.copyWith(sendingOtp:false,otpFailure:failure));}}
 Future<void> _verify(RegisterOtpSubmitted e,Emitter<RegisterState> emit) async {final d=draft;if(d==null||state.busy)return;emit(state.copyWith(registering:true,clearOtpFailure:true));final r=await _register(RegisterRequest(name:d.name,phone:d.phone,otp:e.otp,password:d.password,locale:d.locale));if(emit.isDone)return;switch(r){case Success(:final value):try{await TokenStorage.write(value);}catch(_){emit(state.copyWith(registering:false,otpFailure:const Failure(type:FailureType.unknown)));return;}emit(state.copyWith(registering:false,done:true));case Err(:final failure):emit(failure.isDuplicatePhone?RegisterState(failure:failure):state.copyWith(registering:false,otpFailure:failure));}}
}