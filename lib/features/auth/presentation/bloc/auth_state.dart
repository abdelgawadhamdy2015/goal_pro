part of 'auth_bloc.dart';
enum AuthStatus { unknown,loading,authenticated,unauthenticated,failure }
final class AuthState extends Equatable {
 const AuthState({this.status=AuthStatus.unknown,this.me,this.failure});
 final AuthStatus status; final MeResponse? me; final Failure? failure;
 bool get isAuthenticated=>status==AuthStatus.authenticated; MeUser? get user=>me?.user;
 List<String> get permissions=>me?.permissions??const []; bool can(String p)=>permissions.contains(p);
 AuthState copyWith({AuthStatus? status,MeResponse? me,Failure? failure,bool clearFailure=false})=>AuthState(status:status??this.status,me:me??this.me,failure:clearFailure?null:(failure??this.failure));
 @override List<Object?> get props=>[status,me,failure];
}