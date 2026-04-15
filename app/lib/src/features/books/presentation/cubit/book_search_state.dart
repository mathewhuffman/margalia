import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/features/books/models/book_summary.dart';

enum BookShelfMode { popular, search }

class BookSearchState extends Equatable {
  const BookSearchState({
    this.viewStatus = ViewStatus.initial,
    this.query = '',
    this.books = const [],
    this.message,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.page = 1,
    this.total = 0,
    this.mode = BookShelfMode.popular,
  });

  final ViewStatus viewStatus;
  final String query;
  final List<BookSummary> books;
  final String? message;
  final bool hasMore;
  final bool isLoadingMore;
  final int page;
  final int total;
  final BookShelfMode mode;

  bool get hasQuery => query.trim().isNotEmpty;

  BookSearchState copyWith({
    ViewStatus? viewStatus,
    String? query,
    List<BookSummary>? books,
    String? message,
    bool? hasMore,
    bool? isLoadingMore,
    int? page,
    int? total,
    BookShelfMode? mode,
    bool clearMessage = false,
  }) {
    return BookSearchState(
      viewStatus: viewStatus ?? this.viewStatus,
      query: query ?? this.query,
      books: books ?? this.books,
      message: clearMessage ? null : message ?? this.message,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      page: page ?? this.page,
      total: total ?? this.total,
      mode: mode ?? this.mode,
    );
  }

  @override
  List<Object?> get props => [
    viewStatus,
    query,
    books,
    message,
    hasMore,
    isLoadingMore,
    page,
    total,
    mode,
  ];
}
