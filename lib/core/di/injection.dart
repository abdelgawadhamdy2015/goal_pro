import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/datasources/mock_auth_datasource.dart';
import '../../features/auth/data/mock_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository_contract.dart';
import '../../features/auth/domain/usecases/get_me_usecase.dart';
import '../../features/auth/domain/usecases/get_staff_invite_usecase.dart';
import '../../features/auth/domain/usecases/accept_staff_invite_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/send_otp_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/localization/data/datasources/locale_remote_datasource.dart';
import '../../features/localization/data/repositories/locale_repository_impl.dart';
import '../../features/localization/domain/repositories/locale_repository.dart';
import '../../features/localization/domain/usecases/sync_locale.dart';
import '../../features/localization/presentation/bloc/locale_bloc.dart';
import '../auth/session_events.dart';
import '../config/app_env.dart';
import '../connectivity/connectivity_bloc.dart';
import '../network/api_service.dart';
import '../network/dio_factory.dart';
import '../router/app_router.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  getIt
    ..registerLazySingleton<SessionEvents>(SessionEvents.new)
    ..registerLazySingleton<Dio>(() => DioFactory.create(getIt<SessionEvents>()))
    ..registerLazySingleton<ApiService>(() => ApiService(getIt<Dio>()))
    ..registerFactory<ConnectivityBloc>(() => ConnectivityBloc())
    ..registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSource(getIt<ApiService>()));

  getIt.registerLazySingleton<AuthRepositoryContract>(() {
    if (AppEnv.useMockAuth) return MockAuthRepository(MockAuthDataSource());
    return AuthRepository(getIt<AuthRemoteDataSource>());
  });

  getIt
    ..registerLazySingleton(() => LoginUseCase(getIt()))
    ..registerLazySingleton(() => GetMeUseCase(getIt()))
    ..registerLazySingleton(() => SendOtpUseCase(getIt()))
    ..registerLazySingleton(() => RegisterUseCase(getIt()))
    ..registerLazySingleton(() => GetStaffInviteUseCase(getIt()))
    ..registerLazySingleton(() => AcceptStaffInviteUseCase(getIt()))
    ..registerLazySingleton<AuthBloc>(() => AuthBloc(login: getIt(), getMe: getIt()))
    ..registerLazySingleton<GoRouter>(() => buildRouter(getIt<AuthBloc>(), getIt<SessionEvents>()));

  getIt
    ..registerLazySingleton<LocaleRemoteDataSource>(() => LocaleRemoteDataSourceImpl(getIt<ApiService>()))
    ..registerLazySingleton<LocaleRepository>(() => LocaleRepositoryImpl(getIt()))
    ..registerLazySingleton(() => SyncLocale(getIt()))
    ..registerFactory(() => LocaleBloc(getIt()));
}