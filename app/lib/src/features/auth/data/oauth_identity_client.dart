import 'package:margalia_app/src/features/auth/data/oauth_exchange_payload.dart';

abstract interface class OAuthIdentityClient {
  Future<OAuthExchangePayload> signInWithGoogle();

  Future<OAuthExchangePayload> signInWithApple();
}
