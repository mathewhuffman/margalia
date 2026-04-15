import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:margalia_app/src/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:margalia_app/src/features/auth/presentation/cubit/auth_state.dart';
import 'package:margalia_app/src/features/auth/presentation/screens/launch_screen.dart';
import 'package:margalia_app/src/features/auth/presentation/screens/login_screen.dart';
import 'package:margalia_app/src/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:margalia_app/src/features/books/data/books_repository.dart';
import 'package:margalia_app/src/features/books/data/user_books_repository.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_detail_cubit.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_journey_cubit.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_search_cubit.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/continue_reading_cubit.dart';
import 'package:margalia_app/src/features/books/presentation/screens/book_detail_screen.dart';
import 'package:margalia_app/src/features/books/presentation/screens/book_journey_screen.dart';
import 'package:margalia_app/src/features/books/presentation/screens/book_search_screen.dart';
import 'package:margalia_app/src/features/home/presentation/screens/home_screen.dart';
import 'package:margalia_app/src/features/profile/presentation/screens/profile_screen.dart';
import 'package:margalia_app/src/features/thoughts/data/thoughts_repository.dart';
import 'package:margalia_app/src/features/thoughts/presentation/cubit/book_thoughts_cubit.dart';
import 'package:margalia_app/src/features/thoughts/presentation/screens/book_thoughts_screen.dart';

class AppRouter {
  AppRouter({
    required AuthCubit authCubit,
    required Listenable refreshListenable,
  }) : router = GoRouter(
         initialLocation: '/',
         refreshListenable: refreshListenable,
         routes: [
           GoRoute(
             path: '/',
             builder: (context, state) => const LaunchScreen(),
           ),
           GoRoute(
             path: '/onboarding',
             builder: (context, state) => const OnboardingScreen(),
           ),
           GoRoute(
             path: '/login',
             builder: (context, state) => const LoginScreen(),
           ),
           GoRoute(
             path: '/home',
             builder: (context, state) => BlocProvider(
               create: (_) => ContinueReadingCubit(
                 userBooksRepository: context.read<UserBooksRepository>(),
               )..load(),
               child: const HomeScreen(),
             ),
           ),
           GoRoute(
             path: '/books',
             builder: (context, state) => BlocProvider(
               create: (_) => BookSearchCubit(
                 booksRepository: context.read<BooksRepository>(),
               )..loadPopularBooks(),
               child: const BookSearchScreen(),
             ),
           ),
           GoRoute(
             path: '/book/:bookId',
             builder: (context, state) {
               final bookId = state.pathParameters['bookId'] ?? '';

               return MultiBlocProvider(
                 providers: [
                   BlocProvider(
                     create: (_) => BookDetailCubit(
                       booksRepository: context.read<BooksRepository>(),
                     )..loadBook(bookId),
                   ),
                   BlocProvider(
                     create: (_) => BookJourneyCubit(
                       userBooksRepository: context.read<UserBooksRepository>(),
                     )..loadProgress(bookId),
                   ),
                 ],
                 child: BookDetailScreen(bookId: bookId),
               );
             },
           ),
           GoRoute(
             path: '/book/:bookId/thoughts',
             builder: (context, state) {
               final bookId = state.pathParameters['bookId'] ?? '';
               final chapterId = state.uri.queryParameters['chapterId'];

               return BlocProvider(
                 create: (_) => BookThoughtsCubit(
                   booksRepository: context.read<BooksRepository>(),
                   userBooksRepository: context.read<UserBooksRepository>(),
                   thoughtsRepository: context.read<ThoughtsRepository>(),
                 )..load(bookId, chapterId: chapterId),
                 child: BookThoughtsScreen(bookId: bookId),
               );
             },
           ),
           GoRoute(
             path: '/book/:bookId/journey',
             builder: (context, state) {
               final bookId = state.pathParameters['bookId'] ?? '';

               return MultiBlocProvider(
                 providers: [
                   BlocProvider(
                     create: (_) => BookDetailCubit(
                       booksRepository: context.read<BooksRepository>(),
                     )..loadBook(bookId),
                   ),
                   BlocProvider(
                     create: (_) => BookJourneyCubit(
                       userBooksRepository: context.read<UserBooksRepository>(),
                     )..loadProgress(bookId),
                   ),
                 ],
                 child: BookJourneyScreen(bookId: bookId),
               );
             },
           ),
           GoRoute(
             path: '/profile',
             builder: (context, state) => const ProfileScreen(),
           ),
         ],
         redirect: (context, state) {
           final authState = authCubit.state;
           final location = state.uri.path;

           // App startup restore uses the launch screen.
           if (authState.status == AuthStatus.initial) {
             return location == '/' ? null : '/';
           }

           // During an in-progress auth action, stay on the current route so
           // sign-in does not bounce the user back through onboarding.
           if (authState.status == AuthStatus.loading) {
             return null;
           }

           // Authenticated — go home.
           if (authState.status == AuthStatus.authenticated) {
             if (location == '/' ||
                 location == '/login' ||
                 location == '/onboarding') {
               return '/home';
             }
             return null;
           }

           // Unauthenticated — allow onboarding and login.
           if (location == '/onboarding' || location == '/login') {
             return null;
           }
           return '/onboarding';
         },
       );

  final GoRouter router;
}
