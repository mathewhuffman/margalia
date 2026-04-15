import 'package:dio/dio.dart';
import 'package:margalia_app/src/core/config/app_environment.dart';
import 'package:margalia_app/src/core/network/auth_token_store.dart';
import 'package:margalia_app/src/features/auth/data/auth_failure.dart';
import 'package:margalia_app/src/features/auth/data/oauth_exchange_payload.dart';
import 'package:margalia_app/src/features/auth/data/oauth_identity_client.dart';
import 'package:margalia_app/src/shared/models/app_user.dart';

class AuthRepository {
  AuthRepository({
    required Dio dio,
    required AuthTokenStore authTokenStore,
    required AppEnvironment environment,
    required OAuthIdentityClient identityClient,
  }) : _dio = dio,
       _authTokenStore = authTokenStore,
       _environment = environment,
       _identityClient = identityClient;

  final Dio _dio;
  final AuthTokenStore _authTokenStore;
  final AppEnvironment _environment;
  final OAuthIdentityClient _identityClient;

  Future<AppUser?> restoreSession() async {
    final accessToken = _authTokenStore.accessToken;
    final refreshToken = _authTokenStore.refreshToken;

    if ((accessToken == null || accessToken.isEmpty) &&
        (refreshToken == null || refreshToken.isEmpty)) {
      return null;
    }

    if (accessToken == _previewToken) {
      return _previewUser;
    }

    if (accessToken != null && accessToken.isNotEmpty) {
      final user = await _fetchCurrentUser();

      if (user != null) {
        return user;
      }
    }

    return _refreshPersistedSession(refreshToken);
  }

  Future<AppUser> continueWithPreview() async {
    if (!_environment.enablePreviewAuth) {
      throw StateError('Preview auth is disabled for this environment.');
    }

    await Future<void>.delayed(const Duration(milliseconds: 350));
    await _authTokenStore.writeSession(accessToken: _previewToken);

    return _previewUser;
  }

  Future<AppUser> signInWithGoogle() async {
    final payload = await _identityClient.signInWithGoogle();
    return _exchangeOAuthPayload(payload);
  }

  Future<AppUser> signInWithApple() async {
    final payload = await _identityClient.signInWithApple();
    return _exchangeOAuthPayload(payload);
  }

  Future<void> signOut() async {
    final accessToken = _authTokenStore.accessToken;

    if (accessToken == null || accessToken == _previewToken) {
      await _authTokenStore.clear();
      return;
    }

    try {
      await _dio.post<void>('/auth/logout');
    } on DioException {
      // Ignore logout failures on the client and clear local state regardless.
    } finally {
      await _authTokenStore.clear();
    }
  }

  Future<AppUser> _exchangeOAuthPayload(OAuthExchangePayload payload) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/oauth/exchange',
        data: {...payload.toJson(), 'returnRefreshToken': true},
      );

      return _persistSession(
        response.data,
        fallbackRefreshToken: _authTokenStore.refreshToken,
      );
    } on DioException catch (error) {
      throw _mapDioException(
        error,
        fallbackMessage: 'We could not sign you in right now.',
      );
    }
  }

  Future<AppUser?> _fetchCurrentUser() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/users/me');
      final data = response.data;

      if (data == null) {
        throw const AuthFailure(
          'The server returned an empty response for your profile.',
        );
      }

      return AppUser.fromJson(data);
    } on DioException catch (error) {
      if (_isUnauthorized(error)) {
        return null;
      }

      throw _mapDioException(
        error,
        fallbackMessage: 'We could not reach your account right now.',
      );
    }
  }

  Future<AppUser?> _refreshPersistedSession(String? refreshToken) async {
    if (refreshToken == null || refreshToken.isEmpty) {
      await _authTokenStore.clear();
      return null;
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken, 'returnRefreshToken': true},
      );

      return _persistSession(response.data, fallbackRefreshToken: refreshToken);
    } on DioException catch (error) {
      if (_isUnauthorized(error)) {
        await _authTokenStore.clear();
        return null;
      }

      throw _mapDioException(
        error,
        fallbackMessage: 'We could not refresh your session right now.',
      );
    }
  }

  Future<AppUser> _persistSession(
    Map<String, dynamic>? data, {
    String? fallbackRefreshToken,
  }) async {
    if (data == null) {
      throw const AuthFailure('The server returned an empty auth response.');
    }

    final accessToken = data['accessToken'] as String?;
    final refreshToken =
        data['refreshToken'] as String? ?? fallbackRefreshToken;
    final userJson = data['user'];

    if (accessToken == null || accessToken.isEmpty) {
      throw const AuthFailure('The server did not return an access token.');
    }

    if (userJson is! Map<String, dynamic>) {
      throw const AuthFailure('The server did not return a usable user.');
    }

    await _authTokenStore.writeSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    return AppUser.fromJson(userJson);
  }

  AuthFailure _mapDioException(
    DioException error, {
    required String fallbackMessage,
  }) {
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const AuthFailure(
        'We could not reach Margalia right now. Check your connection and try again.',
      );
    }

    final data = error.response?.data;

    if (data is Map<String, dynamic>) {
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        return AuthFailure(message);
      }

      if (message is List) {
        final joined = message.whereType<String>().join('\n');

        if (joined.isNotEmpty) {
          return AuthFailure(joined);
        }
      }
    }

    return AuthFailure(fallbackMessage);
  }

  bool _isUnauthorized(DioException error) {
    final statusCode = error.response?.statusCode;
    return statusCode == 401 || statusCode == 403;
  }

  static const _previewToken = 'preview-session';
  static const _previewUser = AppUser(
    id: 'preview-reader',
    email: 'preview@margalia.app',
    name: 'Preview Reader',
    avatarUrl: null,
  );
}
