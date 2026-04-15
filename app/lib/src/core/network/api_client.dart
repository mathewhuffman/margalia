import 'package:dio/dio.dart';
import 'package:margalia_app/src/core/config/app_environment.dart';
import 'package:margalia_app/src/core/network/auth_token_store.dart';

class ApiClient {
  ApiClient({
    required AppEnvironment environment,
    required AuthTokenStore authTokenStore,
  }) : dio = Dio(
         BaseOptions(
           baseUrl: environment.apiBaseUrl,
           connectTimeout: const Duration(seconds: 10),
           receiveTimeout: const Duration(seconds: 10),
           sendTimeout: const Duration(seconds: 10),
           headers: const {
             'Accept': 'application/json',
             'Content-Type': 'application/json',
           },
         ),
       ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final accessToken = authTokenStore.accessToken;

          if (accessToken != null && accessToken.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $accessToken';
          }

          handler.next(options);
        },
      ),
    );
  }

  final Dio dio;
}
