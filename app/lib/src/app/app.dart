import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:margalia_app/src/core/config/app_environment.dart';
import 'package:margalia_app/src/core/routing/app_router.dart';
import 'package:margalia_app/src/core/routing/router_refresh_notifier.dart';
import 'package:margalia_app/src/core/theme/app_theme.dart';
import 'package:margalia_app/src/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:margalia_app/src/features/books/data/books_repository.dart';
import 'package:margalia_app/src/features/books/data/user_books_repository.dart';
import 'package:margalia_app/src/features/profile/presentation/cubit/journey_theme_cubit.dart';
import 'package:margalia_app/src/features/thoughts/data/thoughts_repository.dart';

class MargaliaApp extends StatefulWidget {
  const MargaliaApp({
    super.key,
    required this.environment,
    required this.authCubit,
    required this.journeyThemeCubit,
    required this.booksRepository,
    required this.userBooksRepository,
    required this.thoughtsRepository,
  });

  final AppEnvironment environment;
  final AuthCubit authCubit;
  final JourneyThemeCubit journeyThemeCubit;
  final BooksRepository booksRepository;
  final UserBooksRepository userBooksRepository;
  final ThoughtsRepository thoughtsRepository;

  @override
  State<MargaliaApp> createState() => _MargaliaAppState();
}

class _MargaliaAppState extends State<MargaliaApp> {
  late final RouterRefreshNotifier _routerRefreshNotifier;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _routerRefreshNotifier = RouterRefreshNotifier(widget.authCubit.stream);
    _appRouter = AppRouter(
      authCubit: widget.authCubit,
      refreshListenable: _routerRefreshNotifier,
    );
    widget.authCubit.restoreSession();
  }

  @override
  void dispose() {
    _routerRefreshNotifier.dispose();
    widget.authCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<BooksRepository>.value(
          value: widget.booksRepository,
        ),
        RepositoryProvider<UserBooksRepository>.value(
          value: widget.userBooksRepository,
        ),
        RepositoryProvider<ThoughtsRepository>.value(
          value: widget.thoughtsRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: widget.authCubit),
          BlocProvider.value(value: widget.journeyThemeCubit),
        ],
        child: MaterialApp.router(
          title: 'Margalia',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          routerConfig: _appRouter.router,
        ),
      ),
    );
  }
}
