abstract final class ApiConstants {
  /// Override: flutter run --dart-define=API_BASE_URL=https://staging.api.goalpro.app
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.goalpro.app',
  );

  // TD-04
  static const String token = '/api/v1/auth/token'; // POST
  static const String me =
      '/api/v1/me'; // GET (role + children) | PATCH { locale }
  static const String otpSend = '/api/v1/auth/otp/send'; // POST
  static const String register = '/api/v1/auth/register'; // POST
  // ASSUMPTION: GET returns academy / inviter / role / groups for prefill.
  static const String staffInvite = '/api/v1/staff-invites/{token}'; // GET
  static const String staffInviteAccept =
      '/api/v1/staff-invites/{token}/accept'; // POST
  static const String openApi = '/docs/api.json';
}
