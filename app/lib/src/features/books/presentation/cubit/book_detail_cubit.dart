import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/features/books/data/books_failure.dart';
import 'package:margalia_app/src/features/books/data/books_repository.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_detail_state.dart';

class BookDetailCubit extends Cubit<BookDetailState> {
  BookDetailCubit({required BooksRepository booksRepository})
    : _booksRepository = booksRepository,
      super(const BookDetailState());

  final BooksRepository _booksRepository;

  Future<void> loadBook(String bookId) async {
    emit(state.copyWith(viewStatus: ViewStatus.loading, clearMessage: true));

    try {
      final book = await _booksRepository.getBookDetail(bookId);

      emit(
        state.copyWith(
          viewStatus: ViewStatus.success,
          book: book,
          clearMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          viewStatus: ViewStatus.failure,
          message: error is BooksFailure
              ? error.message
              : 'We could not load that book right now.',
        ),
      );
    }
  }
}
