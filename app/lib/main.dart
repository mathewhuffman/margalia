import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:margalia_app/src/app/app.dart';
import 'package:margalia_app/src/app/app_bloc_observer.dart';
import 'package:margalia_app/src/core/config/app_environment.dart';
import 'package:margalia_app/src/core/network/api_client.dart';
import 'package:margalia_app/src/core/network/auth_token_store.dart';
import 'package:margalia_app/src/features/auth/data/auth_repository.dart';
import 'package:margalia_app/src/features/auth/data/device_oauth_identity_client.dart';
import 'package:margalia_app/src/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:margalia_app/src/features/books/data/books_repository.dart';
import 'package:margalia_app/src/features/books/data/user_books_repository.dart';
import 'package:margalia_app/src/features/profile/presentation/cubit/journey_theme_cubit.dart';
import 'package:margalia_app/src/features/thoughts/data/thoughts_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = AppBlocObserver();

  final environment = AppEnvironment.fromDefines();
  final authTokenStore = AuthTokenStore();
  final prefsFuture = SharedPreferences.getInstance();
  await authTokenStore.hydrate();
  final prefs = await prefsFuture;
  final apiClient = ApiClient(
    environment: environment,
    authTokenStore: authTokenStore,
  );
  final identityClient = DeviceOAuthIdentityClient(environment: environment);
  final authRepository = AuthRepository(
    dio: apiClient.dio,
    authTokenStore: authTokenStore,
    environment: environment,
    identityClient: identityClient,
  );
  final authCubit = AuthCubit(
    authRepository: authRepository,
    previewAuthEnabled: environment.enablePreviewAuth,
  );
  final booksRepository = BooksRepository(dio: apiClient.dio);
  final userBooksRepository = UserBooksRepository(dio: apiClient.dio);
  final thoughtsRepository = ThoughtsRepository(dio: apiClient.dio);
  final journeyThemeCubit = JourneyThemeCubit(prefs: prefs);

  runApp(
    MargaliaApp(
      environment: environment,
      authCubit: authCubit,
      journeyThemeCubit: journeyThemeCubit,
      booksRepository: booksRepository,
      userBooksRepository: userBooksRepository,
      thoughtsRepository: thoughtsRepository,
    ),
  );
}
