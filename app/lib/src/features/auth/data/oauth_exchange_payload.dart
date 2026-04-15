enum OAuthProvider { google, apple }

class OAuthExchangePayload {
  const OAuthExchangePayload({
    required this.provider,
    required this.idToken,
    this.displayName,
    this.avatarUrl,
  });

  final OAuthProvider provider;
  final String idToken;
  final String? displayName;
  final String? avatarUrl;

  Map<String, dynamic> toJson() {
    return {
      'provider': provider.name.toUpperCase(),
      'idToken': idToken,
      if (displayName != null && displayName!.isNotEmpty)
        'displayName': displayName,
      if (avatarUrl != null && avatarUrl!.isNotEmpty) 'avatarUrl': avatarUrl,
    };
  }
}
