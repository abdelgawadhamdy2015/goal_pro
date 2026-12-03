class AcceptInviteRequest {
  const AcceptInviteRequest({
    required this.password,
    required this.passwordConfirmation,
  });

  final String password;
  final String passwordConfirmation;

  Map<String, dynamic> toJson() => {
    'password': password,
    'password_confirmation': passwordConfirmation,
  };
}
