import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/features/books/models/book_detail.dart';
import 'package:margalia_app/src/features/books/models/chapter_summary.dart';
import 'package:margalia_app/src/features/books/models/user_book.dart';
import 'package:margalia_app/src/features/thoughts/models/chapter_thought.dart';

class BookThoughtsState extends Equatable {
  const BookThoughtsState({
    this.viewStatus = ViewStatus.initial,
    this.book,
    this.userBook,
    this.activeChapterId,
    this.thoughts = const [],
    this.currentPage = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isSubmitting = false,
    this.isSwitchingScope = false,
    this.isStartingJourney = false,
    this.message,
  });

  final ViewStatus viewStatus;
  final BookDetail? book;
  final UserBook? userBook;
  final String? activeChapterId;
  final List<ChapterThought> thoughts;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isSubmitting;
  final bool isSwitchingScope;
  final bool isStartingJourney;
  final String? message;

  bool get hasStarted => userBook != null;

  ChapterSummary? activeChapter() {
    final currentBook = book;
    if (currentBook == null || activeChapterId == null) {
      return null;
    }

    for (final chapter in currentBook.chapters) {
      if (chapter.id == activeChapterId) {
        return chapter;
      }
    }

    return null;
  }

  BookThoughtsState copyWith({
    ViewStatus? viewStatus,
    BookDetail? book,
    UserBook? userBook,
    String? activeChapterId,
    bool clearActiveChapterId = false,
    List<ChapterThought>? thoughts,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isSubmitting,
    bool? isSwitchingScope,
    bool? isStartingJourney,
    String? message,
    bool clearMessage = false,
  }) {
    return BookThoughtsState(
      viewStatus: viewStatus ?? this.viewStatus,
      book: book ?? this.book,
      userBook: userBook ?? this.userBook,
      activeChapterId: clearActiveChapterId
          ? null
          : activeChapterId ?? this.activeChapterId,
      thoughts: thoughts ?? this.thoughts,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSwitchingScope: isSwitchingScope ?? this.isSwitchingScope,
      isStartingJourney: isStartingJourney ?? this.isStartingJourney,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
    viewStatus,
    book,
    userBook,
    activeChapterId,
    thoughts,
    currentPage,
    hasMore,
    isLoadingMore,
    isSubmitting,
    isSwitchingScope,
    isStartingJourney,
    message,
  ];
}
