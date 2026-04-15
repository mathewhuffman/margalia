import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margalia_app/src/core/config/app_environment.dart';
import 'package:margalia_app/src/core/network/auth_token_store.dart';
import 'package:margalia_app/src/features/auth/data/auth_repository.dart';
import 'package:margalia_app/src/features/auth/data/oauth_exchange_payload.dart';
import 'package:margalia_app/src/features/auth/data/oauth_identity_client.dart';
import 'package:margalia_app/src/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:margalia_app/src/features/auth/presentation/screens/login_screen.dart';

void main() {
  testWidgets('login screen renders Margalia title', (tester) async {
    final authCubit = AuthCubit(
      authRepository: AuthRepository(
        dio: Dio(),
        authTokenStore: AuthTokenStore(),
        environment: const AppEnvironment(
          name: 'test',
          apiBaseUrl: 'http://localhost:3000/api',
          wsBaseUrl: 'http://localhost:3000/live',
          enablePreviewAuth: true,
        ),
        identityClient: _FakeOAuthIdentityClient(),
      ),
      previewAuthEnabled: true,
    );

    await tester.pumpWidget(
      BlocProvider.value(
        value: authCubit,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    expect(find.text('Margalia'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);

    await authCubit.close();
  });
}

class _FakeOAuthIdentityClient implements OAuthIdentityClient {
  @override
  Future<OAuthExchangePayload> signInWithApple() {
    throw UnimplementedError();
  }

  @override
  Future<OAuthExchangePayload> signInWithGoogle() {
    throw UnimplementedError();
  }
}
