class RegisterRequest {
  const RegisterRequest({
    required this.name,
    required this.phone,
    required this.otp,
    required this.password,
    required this.locale,
  });

  final String name;
  final String phone;
  final String otp;
  final String password;

  /// "ar" | "en"
  final String locale;

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'otp': otp,
    'password': password,
    'locale': locale,
  };
}
