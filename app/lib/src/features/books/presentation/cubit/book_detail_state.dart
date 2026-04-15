import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/features/books/models/book_detail.dart';

class BookDetailState extends Equatable {
  const BookDetailState({
    this.viewStatus = ViewStatus.initial,
    this.book,
    this.message,
  });

  final ViewStatus viewStatus;
  final BookDetail? book;
  final String? message;

  BookDetailState copyWith({
    ViewStatus? viewStatus,
    BookDetail? book,
    String? message,
    bool clearMessage = false,
  }) {
    return BookDetailState(
      viewStatus: viewStatus ?? this.viewStatus,
      book: book ?? this.book,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [viewStatus, book, message];
}
