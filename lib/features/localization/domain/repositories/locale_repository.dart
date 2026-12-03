import '../../../../core/result/result.dart';
import '../entities/app_locale.dart';

abstract interface class LocaleRepository {
  /// PATCH /api/v1/me { locale: "ar" | "en" }
  Future<Result<void>> syncLocale(AppLocale locale);
}
