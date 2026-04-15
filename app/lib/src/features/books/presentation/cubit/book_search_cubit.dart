import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/features/books/data/books_failure.dart';
import 'package:margalia_app/src/features/books/data/books_repository.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_search_state.dart';

class BookSearchCubit extends Cubit<BookSearchState> {
  BookSearchCubit({required BooksRepository booksRepository})
    : _booksRepository = booksRepository,
      super(const BookSearchState());

  final BooksRepository _booksRepository;
  int _requestVersion = 0;

  Future<void> loadPopularBooks() async {
    final requestVersion = _nextRequestVersion();

    emit(
      state.copyWith(
        viewStatus: ViewStatus.loading,
        query: '',
        mode: BookShelfMode.popular,
        isLoadingMore: false,
        clearMessage: true,
      ),
    );

    try {
      final response = await _booksRepository.getPopularBooks();

      if (!_isActiveRequest(requestVersion)) {
        return;
      }

      emit(
        state.copyWith(
          viewStatus: ViewStatus.success,
          books: response.items,
          page: response.page,
          total: response.total,
          hasMore: response.hasMore,
          mode: BookShelfMode.popular,
          query: '',
          clearMessage: true,
        ),
      );
    } catch (error) {
      if (!_isActiveRequest(requestVersion)) {
        return;
      }

      emit(
        state.copyWith(
          viewStatus: ViewStatus.failure,
          books: const [],
          message: _messageFromError(
            error,
            fallback: 'We could not load the library right now.',
          ),
          hasMore: false,
          total: 0,
          mode: BookShelfMode.popular,
          query: '',
        ),
      );
    }
  }

  Future<void> search(String rawQuery) async {
    final normalizedQuery = rawQuery.trim();

    if (normalizedQuery.isEmpty) {
      await loadPopularBooks();
      return;
    }

    final requestVersion = _nextRequestVersion();

    emit(
      state.copyWith(
        viewStatus: ViewStatus.loading,
        query: normalizedQuery,
        mode: BookShelfMode.search,
        isLoadingMore: false,
        clearMessage: true,
      ),
    );

    try {
      final response = await _booksRepository.searchBooks(
        query: normalizedQuery,
      );

      if (!_isActiveRequest(requestVersion)) {
        return;
      }

      emit(
        state.copyWith(
          viewStatus: ViewStatus.success,
          query: normalizedQuery,
          books: response.items,
          page: response.page,
          total: response.total,
          hasMore: response.hasMore,
          mode: BookShelfMode.search,
          clearMessage: true,
        ),
      );
    } catch (error) {
      if (!_isActiveRequest(requestVersion)) {
        return;
      }

      emit(
        state.copyWith(
          viewStatus: ViewStatus.failure,
          query: normalizedQuery,
          books: const [],
          message: _messageFromError(
            error,
            fallback: 'We could not search books right now.',
          ),
          hasMore: false,
          total: 0,
          mode: BookShelfMode.search,
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || !state.hasQuery) {
      return;
    }

    final requestVersion = _nextRequestVersion();

    emit(state.copyWith(isLoadingMore: true, clearMessage: true));

    try {
      final response = await _booksRepository.searchBooks(
        query: state.query,
        page: state.page + 1,
      );

      if (!_isActiveRequest(requestVersion)) {
        return;
      }

      emit(
        state.copyWith(
          viewStatus: ViewStatus.success,
          books: [...state.books, ...response.items],
          page: response.page,
          total: response.total,
          hasMore: response.hasMore,
          isLoadingMore: false,
          clearMessage: true,
        ),
      );
    } catch (error) {
      if (!_isActiveRequest(requestVersion)) {
        return;
      }

      emit(
        state.copyWith(
          viewStatus: ViewStatus.success,
          isLoadingMore: false,
          message: _messageFromError(
            error,
            fallback: 'We could not load more books right now.',
          ),
        ),
      );
    }
  }

  Future<void> refresh() async {
    if (state.hasQuery) {
      await search(state.query);
      return;
    }

    await loadPopularBooks();
  }

  String _messageFromError(Object error, {required String fallback}) {
    if (error is BooksFailure) {
      return error.message;
    }

    return fallback;
  }

  int _nextRequestVersion() => ++_requestVersion;

  bool _isActiveRequest(int requestVersion) =>
      !isClosed && requestVersion == _requestVersion;
}
