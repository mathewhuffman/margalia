import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:margalia_app/src/core/config/app_environment.dart';
import 'package:margalia_app/src/features/auth/data/auth_failure.dart';
import 'package:margalia_app/src/features/auth/data/oauth_exchange_payload.dart';
import 'package:margalia_app/src/features/auth/data/oauth_identity_client.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class DeviceOAuthIdentityClient implements OAuthIdentityClient {
  DeviceOAuthIdentityClient({
    required AppEnvironment environment,
    GoogleSignIn? googleSignIn,
  }) : _environment = environment,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final AppEnvironment _environment;
  final GoogleSignIn _googleSignIn;

  bool _googleInitialized = false;

  @override
  Future<OAuthExchangePayload> signInWithGoogle() async {
    try {
      await _ensureGoogleInitialized();

      if (!_googleSignIn.supportsAuthenticate()) {
        throw const AuthFailure(
          'Google sign-in on web needs the Google client configuration and SDK button wiring before it can be used here.',
        );
      }

      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailure(
          'Google did not return an ID token for this sign-in attempt.',
        );
      }

      return OAuthExchangePayload(
        provider: OAuthProvider.google,
        idToken: idToken,
        displayName: account.displayName,
        avatarUrl: account.photoUrl,
      );
    } on AuthFailure {
      rethrow;
    } on GoogleSignInException catch (error) {
      throw AuthFailure(_googleErrorMessage(error));
    } on UnsupportedError {
      throw const AuthFailure(
        'Google sign-in is not available on this platform yet.',
      );
    } catch (_) {
      throw const AuthFailure('Google sign-in could not be started right now.');
    }
  }

  @override
  Future<OAuthExchangePayload> signInWithApple() async {
    try {
      final isAvailable = await SignInWithApple.isAvailable();

      if (!isAvailable) {
        throw const AuthFailure(
          'Apple sign-in is not available on this device.',
        );
      }

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        webAuthenticationOptions: _appleWebAuthenticationOptions,
      );
      final identityToken = credential.identityToken;

      if (identityToken == null || identityToken.isEmpty) {
        throw const AuthFailure(
          'Apple did not return an identity token for this sign-in attempt.',
        );
      }

      final displayName = [credential.givenName, credential.familyName]
          .whereType<String>()
          .map((value) => value.trim())
          .where((value) {
            return value.isNotEmpty;
          })
          .join(' ');

      return OAuthExchangePayload(
        provider: OAuthProvider.apple,
        idToken: identityToken,
        displayName: displayName.isEmpty ? null : displayName,
      );
    } on AuthFailure {
      rethrow;
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        throw const AuthFailure('Apple sign-in was cancelled.');
      }

      throw AuthFailure(
        'Apple sign-in could not be completed: ${error.message}',
      );
    } on SignInWithAppleNotSupportedException {
      throw const AuthFailure('Apple sign-in is not available on this device.');
    } on SignInWithAppleException catch (error) {
      throw AuthFailure('Apple sign-in could not be completed: $error');
    } catch (_) {
      throw const AuthFailure('Apple sign-in could not be started right now.');
    }
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) {
      return;
    }

    await _googleSignIn.initialize(
      clientId: _environment.googleClientIdOrNull,
      serverClientId: _environment.googleServerClientIdOrNull,
    );
    _googleInitialized = true;
  }

  WebAuthenticationOptions? get _appleWebAuthenticationOptions {
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }

    final serviceId = _environment.appleServiceIdOrNull;
    final redirectUrl = _environment.appleRedirectUrlOrNull;

    if (serviceId == null || redirectUrl == null) {
      throw const AuthFailure(
        'Apple sign-in on web and Android needs APPLE_SERVICE_ID and APPLE_REDIRECT_URL configured.',
      );
    }

    return WebAuthenticationOptions(
      clientId: serviceId,
      redirectUri: Uri.parse(redirectUrl),
    );
  }

  String _googleErrorMessage(GoogleSignInException error) {
    switch (error.code) {
      case GoogleSignInExceptionCode.canceled:
        return 'Google sign-in was cancelled.';
      case GoogleSignInExceptionCode.clientConfigurationError:
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Google sign-in needs platform OAuth configuration before it can be used.';
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'Google sign-in is unavailable until the app is in the foreground again.';
      case GoogleSignInExceptionCode.interrupted:
        return 'Google sign-in was interrupted. Please try again.';
      case GoogleSignInExceptionCode.userMismatch:
        return 'Google sign-in returned a different account than expected.';
      case GoogleSignInExceptionCode.unknownError:
        return error.description ??
            'Google sign-in could not be completed right now.';
    }
  }
}
