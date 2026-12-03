class TokenResponse {
  const TokenResponse({required this.token});
  final String token;

  // TODO: confirm key name against /docs/api.json.
  factory TokenResponse.fromJson(Map<String, dynamic> json) {
    final t = json['token'] ?? json['access_token'] ?? json['plain_text_token'];
    return TokenResponse(token: t?.toString() ?? '');
  }
}
