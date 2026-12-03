import 'package:get_it/get_it.dart';

import '../../features/localization/data/datasources/locale_remote_datasource.dart';
import '../../features/localization/data/repositories/locale_repository_impl.dart';
import '../../features/localization/domain/repositories/locale_repository.dart';
import '../../features/localization/domain/usecases/sync_locale.dart';
import '../../features/localization/presentation/bloc/locale_bloc.dart';
import '../network/api_service.dart';
import '../network/dio_factory.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Core: Dio (with stored token) -> Retrofit ApiService
  final dio = await DioFactory.getDio();
  getIt.registerLazySingleton<ApiService>(() => ApiService(dio));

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
