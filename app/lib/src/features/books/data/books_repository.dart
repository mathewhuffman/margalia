import 'package:dio/dio.dart';
import 'package:margalia_app/src/features/books/data/books_failure.dart';
import 'package:margalia_app/src/features/books/models/book_collection_page.dart';
import 'package:margalia_app/src/features/books/models/book_detail.dart';

class BooksRepository {
  BooksRepository({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<BookCollectionPage> getPopularBooks({int limit = 8}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/books/popular',
        queryParameters: {'limit': limit},
      );

      final data = response.data;
      if (data == null) {
        throw const BooksFailure(
          'The server returned an empty library response.',
        );
      }

      return BookCollectionPage.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioException(
        error,
        fallbackMessage: 'We could not load the library right now.',
      );
    }
  }

  Future<BookCollectionPage> searchBooks({
    required String query,
    int page = 1,
    int limit = 12,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/books/search',
        queryParameters: {'q': query, 'page': page, 'limit': limit},
      );

      final data = response.data;
      if (data == null) {
        throw const BooksFailure(
          'The server returned an empty search response.',
        );
      }

      return BookCollectionPage.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioException(
        error,
        fallbackMessage: 'We could not search books right now.',
      );
    }
  }

  Future<BookDetail> getBookDetail(String bookId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/books/$bookId');
      final data = response.data;

      if (data == null) {
        throw const BooksFailure(
          'The server returned an empty book detail response.',
        );
      }

      return BookDetail.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioException(
        error,
        fallbackMessage: 'We could not load that book right now.',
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
