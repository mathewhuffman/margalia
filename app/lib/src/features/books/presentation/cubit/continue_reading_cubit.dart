import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/features/books/data/books_failure.dart';
import 'package:margalia_app/src/features/books/data/user_books_repository.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/continue_reading_state.dart';

class ContinueReadingCubit extends Cubit<ContinueReadingState> {
  ContinueReadingCubit({required UserBooksRepository userBooksRepository})
    : _userBooksRepository = userBooksRepository,
      super(const ContinueReadingState());

  final UserBooksRepository _userBooksRepository;

  Future<void> load() async {
    emit(state.copyWith(viewStatus: ViewStatus.loading, clearMessage: true));

    try {
      final books = await _userBooksRepository.getContinueReading();

      emit(
        state.copyWith(
          viewStatus: ViewStatus.success,
          books: books,
          clearMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          viewStatus: ViewStatus.failure,
          books: const [],
          message: error is BooksFailure
              ? error.message
              : 'We could not load your reading list right now.',
        ),
      );
    }
  }
}
