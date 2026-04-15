import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthTokenStore extends ChangeNotifier {
  AuthTokenStore({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const _accessTokenKey = 'margalia.auth.access_token';
  static const _refreshTokenKey = 'margalia.auth.refresh_token';

  final FlutterSecureStorage _secureStorage;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;

  String? _accessToken;
  String? _refreshToken;

  Future<void> hydrate() async {
    _accessToken = await _secureStorage.read(key: _accessTokenKey);
    _refreshToken = await _secureStorage.read(key: _refreshTokenKey);
    notifyListeners();
  }

  Future<void> writeSession({
    required String accessToken,
    String? refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    await _secureStorage.write(key: _accessTokenKey, value: accessToken);

    if (refreshToken == null || refreshToken.isEmpty) {
      await _secureStorage.delete(key: _refreshTokenKey);
    } else {
      await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
    }

    notifyListeners();
  }

  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
    notifyListeners();
  }
}
