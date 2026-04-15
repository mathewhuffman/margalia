import 'package:dio/dio.dart';
import 'package:margalia_app/src/features/books/data/books_failure.dart';
import 'package:margalia_app/src/features/books/models/user_book.dart';
import 'package:margalia_app/src/features/books/models/user_book_collection_page.dart';

class UserBooksRepository {
  UserBooksRepository({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<UserBook> startJourney(String bookId, {String? chapterId}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/user-books/$bookId/start',
        data: <String, dynamic>{'chapterId': ?chapterId},
      );

      final data = response.data;
      if (data == null) {
        throw const BooksFailure('Could not start the journey.');
      }

      return UserBook.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioException(
        error,
        fallbackMessage: 'We could not start this journey right now.',
      );
    }
  }

  Future<UserBook> updateProgress(
    String bookId, {
    String? currentChapterId,
    int? currentPage,
    double? progressPercent,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/user-books/$bookId/progress',
        data: <String, dynamic>{
          'currentChapterId': ?currentChapterId,
          'currentPage': ?currentPage,
          'progressPercent': ?progressPercent,
        },
      );

      final data = response.data;
      if (data == null) {
        throw const BooksFailure('Could not update reading progress.');
      }

      return UserBook.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioException(
        error,
        fallbackMessage: 'We could not update your progress right now.',
      );
    }
  }

  Future<UserBook> markCompleted(String bookId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/user-books/$bookId/complete',
      );

      final data = response.data;
      if (data == null) {
        throw const BooksFailure('Could not mark the book as completed.');
      }

      return UserBook.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioException(
        error,
        fallbackMessage: 'We could not mark this book as completed right now.',
      );
    }
  }

  Future<UserBookCollectionPage> getUserBooks({
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/user-books',
        queryParameters: {'page': page, 'limit': limit, 'status': ?status},
      );

      final data = response.data;
      if (data == null) {
        throw const BooksFailure('Could not load your books.');
      }

      return UserBookCollectionPage.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioException(
        error,
        fallbackMessage: 'We could not load your books right now.',
      );
    }
  }

  Future<List<UserBook>> getContinueReading() async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/user-books/continue-reading',
      );

      final data = response.data;
      if (data == null) {
        return const [];
      }

      return data
          .whereType<Map<String, dynamic>>()
          .map(UserBook.fromJson)
          .toList(growable: false);
    } on DioException catch (error) {
      throw _mapDioException(
        error,
        fallbackMessage: 'We could not load your reading list right now.',
      );
    }
  }

  Future<UserBook?> getBookProgress(String bookId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/user-books/$bookId/progress',
      );

      final data = response.data;
      if (data == null) {
        return null;
      }

      return UserBook.fromJson(data);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        return null;
      }

      throw _mapDioException(
        error,
        fallbackMessage: 'We could not load your progress right now.',
      );
    }
  }

  BooksFailure _mapDioException(
    DioException error, {
    required String fallbackMessage,
  }) {
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const BooksFailure(
        'We could not reach Margalia right now. Check your connection and try again.',
      );
    }

    final data = error.response?.data;

    if (data is Map<String, dynamic>) {
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        return BooksFailure(message);
      }

      if (message is List) {
        final joined = message.whereType<String>().join('\n');

        if (joined.isNotEmpty) {
          return BooksFailure(joined);
        }
      }
    }

    return BooksFailure(fallbackMessage);
  }
}
