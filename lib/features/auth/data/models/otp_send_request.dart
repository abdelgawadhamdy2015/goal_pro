class OtpSendRequest {
  const OtpSendRequest({required this.phone, this.purpose = 'signup'});

  /// E.164, e.g. +201012345678
  final String phone;
  final String purpose;

  Map<String, dynamic> toJson() => {'phone': phone, 'purpose': purpose};
}
