part of 'register_bloc.dart';
sealed class RegisterEvent extends Equatable {const RegisterEvent();@override List<Object?> get props=>[];}
final class RegisterStarted extends RegisterEvent {const RegisterStarted(this.draft);final RegisterDraft draft;@override List<Object?> get props=>[draft.name,draft.phone,draft.password,draft.locale];}
final class RegisterOtpResent extends RegisterEvent {const RegisterOtpResent();}
final class RegisterOtpSubmitted extends RegisterEvent {const RegisterOtpSubmitted(this.otp);final String otp;@override List<Object?> get props=>[otp];}
final class RegisterFailureCleared extends RegisterEvent {const RegisterFailureCleared();}