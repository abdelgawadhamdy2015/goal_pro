class LoginRequest {
  const LoginRequest({
    required this.phone,
    required this.password,
    this.deviceName = 'goalpro-mobile',
  });

  final String phone;
  final String password;

  /// Sanctum token name.
  final String deviceName;

  // TODO: confirm field names against POST /api/v1/auth/token in /docs/api.json.
  Map<String, dynamic> toJson() => {
        'phone': phone,
        'password': password,
        'device_name': deviceName,
      };
}
