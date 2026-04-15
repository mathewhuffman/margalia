import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/features/books/models/book_journey.dart';
import 'package:margalia_app/src/features/books/models/journey_node.dart';
import 'package:margalia_app/src/features/books/data/books_failure.dart';
import 'package:margalia_app/src/features/books/data/user_books_repository.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_journey_state.dart';

class BookJourneyCubit extends Cubit<BookJourneyState> {
  BookJourneyCubit({required UserBooksRepository userBooksRepository})
    : _userBooksRepository = userBooksRepository,
      super(const BookJourneyState());

  final UserBooksRepository _userBooksRepository;

  Future<void> loadProgress(String bookId) async {
    emit(state.copyWith(viewStatus: ViewStatus.loading, clearMessage: true));

    try {
      final userBook = await _userBooksRepository.getBookProgress(bookId);

      emit(
        state.copyWith(
          viewStatus: ViewStatus.success,
          userBook: userBook,
          hasStarted: userBook != null,
          selectedNodeId: userBook?.progress?.currentChapterId,
          clearMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          viewStatus: ViewStatus.success,
          hasStarted: false,
          message: error is BooksFailure
              ? error.message
              : 'We could not load your journey progress right now.',
        ),
      );
    }
  }

  void selectNode(String nodeId) {
    if (state.selectedNodeId == nodeId) {
      return;
    }

    emit(state.copyWith(selectedNodeId: nodeId, clearMessage: true));
  }

  void clearSelection() {
    if (state.selectedNodeId == null) {
      return;
    }

    emit(state.copyWith(clearSelectedNodeId: true, clearMessage: true));
  }

  Future<void> startJourney(
    String bookId, {
    String? chapterId,
    String? selectedNodeId,
  }) async {
    if (state.isBusy) return;

    emit(
      state.copyWith(
        isStarting: true,
        selectedNodeId: selectedNodeId ?? state.selectedNodeId,
        clearMessage: true,
      ),
    );

    try {
      final userBook = await _userBooksRepository.startJourney(
        bookId,
        chapterId: chapterId,
      );

      emit(
        state.copyWith(
          viewStatus: ViewStatus.success,
          userBook: userBook,
          hasStarted: true,
          isStarting: false,
          selectedNodeId:
              selectedNodeId ??
              userBook.progress?.currentChapterId ??
              state.selectedNodeId,
          clearMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isStarting: false,
          message: error is BooksFailure
              ? error.message
              : 'We could not start this journey right now.',
        ),
      );
    }
  }

  Future<void> updateProgress(
    String bookId, {
    String? currentChapterId,
    int? currentPage,
    double? progressPercent,
    String? selectedNodeId,
  }) async {
    if (state.isBusy) {
      return;
    }

    emit(
      state.copyWith(
        isUpdatingProgress: true,
        selectedNodeId: selectedNodeId ?? state.selectedNodeId,
        clearMessage: true,
      ),
    );

    try {
      final userBook = await _userBooksRepository.updateProgress(
        bookId,
        currentChapterId: currentChapterId,
        currentPage: currentPage,
        progressPercent: progressPercent,
      );

      emit(
        state.copyWith(
          viewStatus: ViewStatus.success,
          userBook: userBook,
          hasStarted: true,
          isUpdatingProgress: false,
          selectedNodeId:
              selectedNodeId ??
              userBook.progress?.currentChapterId ??
              state.selectedNodeId,
          clearMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isUpdatingProgress: false,
          message: error is BooksFailure
              ? error.message
              : 'We could not update your progress right now.',
        ),
      );
    }
  }

  Future<void> travelToNode(
    String bookId, {
    required BookJourney journey,
    required JourneyNode node,
  }) async {
    if (!state.hasStarted) {
      await startJourney(
        bookId,
        chapterId: node.chapterId,
        selectedNodeId: node.id,
      );
      return;
    }

    await updateProgress(
      bookId,
      currentChapterId: node.chapterId,
      progressPercent: _progressPercentForNode(journey, node),
      selectedNodeId: node.id,
    );
  }

  Future<void> markJourneyCompleted(
    String bookId, {
    String? selectedNodeId,
  }) async {
    if (state.isBusy) {
      return;
    }

    emit(
      state.copyWith(
        isMarkingComplete: true,
        selectedNodeId: selectedNodeId ?? state.selectedNodeId,
        clearMessage: true,
      ),
    );

    try {
      final userBook = await _userBooksRepository.markCompleted(bookId);

      emit(
        state.copyWith(
          viewStatus: ViewStatus.success,
          userBook: userBook,
          hasStarted: true,
          isMarkingComplete: false,
          selectedNodeId:
              selectedNodeId ??
              userBook.progress?.currentChapterId ??
              state.selectedNodeId,
          clearMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isMarkingComplete: false,
          message: error is BooksFailure
              ? error.message
              : 'We could not mark this journey complete right now.',
        ),
      );
    }
  }

  double _progressPercentForNode(BookJourney journey, JourneyNode node) {
    if (journey.nodes.length <= 1) {
      return 0;
    }

    final nodeIndex = journey.nodes.indexWhere((item) => item.id == node.id);

    if (nodeIndex <= 0) {
      return 0;
    }

    final percent = (nodeIndex / (journey.nodes.length - 1)) * 100;
    return percent.clamp(0, 99.0).toDouble();
  }
}
