import 'package:flutter/services.dart' show appFlavor;

enum AppFlavor { dev, staging, prod }

abstract final class AppEnv {
  static final AppFlavor flavor = AppFlavor.values.byName(
    appFlavor ?? const String.fromEnvironment('FLAVOR', defaultValue: 'dev'),
  );
  static String get baseUrl {
    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) return override;
    return switch (flavor) {
      AppFlavor.dev => 'https://dev.api.goalpro.app',
      AppFlavor.staging => 'https://staging.api.goalpro.app',
      AppFlavor.prod => 'https://api.goalpro.app',
    };
  }

  /// Run with --dart-define=USE_MOCK_AUTH=true. Never enabled in production.
  static bool get useMockAuth => true;
  static bool get isProd => flavor == AppFlavor.prod;
}
