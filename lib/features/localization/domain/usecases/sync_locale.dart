import '../../../../core/result/result.dart';
import '../entities/app_locale.dart';
import '../repositories/locale_repository.dart';

class SyncLocale {
  const SyncLocale(this._repository);
  final LocaleRepository _repository;

  Future<Result<void>> call(AppLocale locale) => _repository.syncLocale(locale);
}
