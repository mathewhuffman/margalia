import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/features/books/data/books_failure.dart';
import 'package:margalia_app/src/features/books/data/books_repository.dart';
import 'package:margalia_app/src/features/books/data/user_books_repository.dart';
import 'package:margalia_app/src/features/thoughts/data/thoughts_failure.dart';
import 'package:margalia_app/src/features/thoughts/data/thoughts_repository.dart';
import 'package:margalia_app/src/features/thoughts/models/chapter_thought.dart';
import 'package:margalia_app/src/features/thoughts/models/thought_types.dart';
import 'package:margalia_app/src/features/thoughts/presentation/cubit/book_thoughts_state.dart';

class ThoughtImageDraft {
  const ThoughtImageDraft({
    required this.fileName,
    required this.bytes,
    required this.contentType,
  });

  final String fileName;
  final Uint8List bytes;
  final String contentType;
}

class BookThoughtsCubit extends Cubit<BookThoughtsState> {
  BookThoughtsCubit({
    required BooksRepository booksRepository,
    required UserBooksRepository userBooksRepository,
    required ThoughtsRepository thoughtsRepository,
  }) : _booksRepository = booksRepository,
       _userBooksRepository = userBooksRepository,
       _thoughtsRepository = thoughtsRepository,
       super(const BookThoughtsState());

  final BooksRepository _booksRepository;
  final UserBooksRepository _userBooksRepository;
  final ThoughtsRepository _thoughtsRepository;

  Future<void> load(String bookId, {String? chapterId}) async {
    emit(
      state.copyWith(
        viewStatus: ViewStatus.loading,
        thoughts: const [],
        currentPage: 1,
        hasMore: false,
        isLoadingMore: false,
        isSwitchingScope: false,
        clearMessage: true,
        activeChapterId: chapterId,
      ),
    );

    try {
      final bookFuture = _booksRepository.getBookDetail(bookId);
      final userBookFuture = _userBooksRepository.getBookProgress(bookId);
      final book = await bookFuture;
      final userBook = await userBookFuture;
      final resolvedChapterId =
          chapterId ?? userBook?.progress?.currentChapterId;
      final thoughtPage = await _thoughtsRepository.getThoughts(
        bookId,
        chapterId: resolvedChapterId,
      );

      emit(
        state.copyWith(
          viewStatus: ViewStatus.success,
          book: book,
          userBook: userBook,
          activeChapterId: resolvedChapterId,
          thoughts: thoughtPage.items,
          currentPage: thoughtPage.page,
          hasMore: thoughtPage.hasMore,
          clearMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          viewStatus: ViewStatus.failure,
          message: _messageFromError(
            error,
            fallback: 'We could not open this in-book thought space right now.',
          ),
        ),
      );
    }
  }

  Future<void> selectScope(String bookId, {String? chapterId}) async {
    if (state.isSwitchingScope || state.activeChapterId == chapterId) {
      return;
    }

    emit(
      state.copyWith(
        isSwitchingScope: true,
        activeChapterId: chapterId,
        clearMessage: true,
      ),
    );

    try {
      final thoughtPage = await _thoughtsRepository.getThoughts(
        bookId,
        chapterId: chapterId,
      );

      emit(
        state.copyWith(
          viewStatus: ViewStatus.success,
          activeChapterId: chapterId,
          thoughts: thoughtPage.items,
          currentPage: thoughtPage.page,
          hasMore: thoughtPage.hasMore,
          isSwitchingScope: false,
          clearMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isSwitchingScope: false,
          message: _messageFromError(
            error,
            fallback:
                'We could not move to that chapter view right now. Please try again.',
          ),
        ),
      );
    }
  }

  Future<void> loadMore(String bookId) async {
    if (state.isLoadingMore || !state.hasMore) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true, clearMessage: true));

    try {
      final nextPage = await _thoughtsRepository.getThoughts(
        bookId,
        chapterId: state.activeChapterId,
        page: state.currentPage + 1,
      );

      emit(
        state.copyWith(
          thoughts: [...state.thoughts, ...nextPage.items],
          currentPage: nextPage.page,
          hasMore: nextPage.hasMore,
          isLoadingMore: false,
          clearMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          message: _messageFromError(
            error,
            fallback:
                'We could not load more thoughts right now. Please try again.',
          ),
        ),
      );
    }
  }

  Future<void> startJourney(String bookId) async {
    if (state.isStartingJourney || state.userBook != null) {
      return;
    }

    emit(state.copyWith(isStartingJourney: true, clearMessage: true));

    try {
      final userBook = await _userBooksRepository.startJourney(
        bookId,
        chapterId: state.activeChapterId,
      );

      emit(
        state.copyWith(
          userBook: userBook,
          isStartingJourney: false,
          clearMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isStartingJourney: false,
          message: _messageFromError(
            error,
            fallback: 'We could not start this journey right now.',
          ),
        ),
      );
    }
  }

  Future<ChapterThought?> createThought(
    String bookId, {
    required String text,
    int? pageNumber,
    required ThoughtVisibilityType visibilityType,
    List<String> targetUserIds = const [],
    List<String> targetClubIds = const [],
    List<ThoughtHighlightDraft> highlights = const [],
    List<ThoughtImageDraft> images = const [],
    List<ThoughtTagDraft> tags = const [],
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    if (state.userBook == null) {
      await startJourney(bookId);
      if (state.userBook == null) {
        return null;
      }
    }

    emit(state.copyWith(isSubmitting: true, clearMessage: true));

    try {
      final media = <ThoughtMediaDraft>[];

      for (final image in images) {
        final instruction = await _thoughtsRepository
            .createMediaUploadInstruction(
              bookId,
              mediaType: ThoughtMediaType.image,
              fileName: image.fileName,
              contentType: image.contentType,
            );
        await _thoughtsRepository.uploadBinary(
          instruction: instruction,
          bytes: image.bytes,
        );
        media.add(
          ThoughtMediaDraft(
            mediaType: ThoughtMediaType.image,
            storageKey: instruction.storageKey,
            fileName: image.fileName,
            contentType: image.contentType,
          ),
        );
      }

      final createdThought = await _thoughtsRepository.createThought(
        bookId,
        chapterId: state.activeChapterId,
        pageNumber: pageNumber,
        text: text.trim(),
        visibilityType: visibilityType,
        targetUserIds: targetUserIds,
        targetClubIds: targetClubIds,
        media: media,
        highlights: highlights,
        tags: tags,
      );

      final updatedThoughts = createdThought.chapterId == state.activeChapterId
          ? [createdThought, ...state.thoughts]
          : state.thoughts;

      emit(
        state.copyWith(
          isSubmitting: false,
          thoughts: updatedThoughts,
          clearMessage: true,
        ),
      );

      return createdThought;
    } catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          message: _messageFromError(
            error,
            fallback: 'We could not publish this thought right now.',
          ),
        ),
      );
      return null;
    }
  }

  String _messageFromError(Object error, {required String fallback}) {
    if (error is ThoughtsFailure) {
      return error.message;
    }

    if (error is BooksFailure) {
      return error.message;
    }

    return fallback;
  }
}
