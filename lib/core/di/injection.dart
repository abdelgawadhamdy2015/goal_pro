import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/me_notifier.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/localization/data/datasources/locale_remote_datasource.dart';
import '../../features/localization/data/repositories/locale_repository_impl.dart';
import '../../features/localization/domain/repositories/locale_repository.dart';
import '../../features/localization/domain/usecases/sync_locale.dart';
import '../../features/localization/presentation/bloc/locale_bloc.dart';
import '../auth/session_events.dart';
import '../connectivity/connectivity_cubit.dart';
import '../network/api_service.dart';
import '../network/dio_factory.dart';
import '../router/app_router.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Core
  getIt
    ..registerLazySingleton<SessionEvents>(() => SessionEvents())
    ..registerLazySingleton<Dio>(
      () => DioFactory.create(getIt<SessionEvents>()),
    )
    ..registerLazySingleton<ApiService>(() => ApiService(getIt<Dio>()))
    ..registerLazySingleton<ConnectivityCubit>(() => ConnectivityCubit());

  // Auth / me
  getIt
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepository(getIt<ApiService>()),
    )
    ..registerLazySingleton<MeNotifier>(
      () => MeNotifier(getIt<AuthRepository>()),
    )
    ..registerLazySingleton<GoRouter>(
      () => buildRouter(getIt<MeNotifier>(), getIt<SessionEvents>()),
    );

  // Localization feature
  getIt
    ..registerLazySingleton<LocaleRemoteDataSource>(
      () => LocaleRemoteDataSourceImpl(getIt<ApiService>()),
    )
    ..registerLazySingleton<LocaleRepository>(
      () => LocaleRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => SyncLocale(getIt()))
    ..registerFactory(() => LocaleBloc(getIt()));
}
