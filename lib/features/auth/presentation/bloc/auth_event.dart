part of 'auth_bloc.dart';
sealed class AuthEvent extends Equatable { const AuthEvent(); @override List<Object?> get props=>[]; }
final class AuthBootstrapRequested extends AuthEvent { const AuthBootstrapRequested(); }
final class AuthRefreshRequested extends AuthEvent { const AuthRefreshRequested(); }
final class AuthLogoutRequested extends AuthEvent { const AuthLogoutRequested(); }
final class AuthLoginRequested extends AuthEvent { const AuthLoginRequested({required this.phone,required this.password}); final String phone,password; @override List<Object?> get props=>[phone,password]; }