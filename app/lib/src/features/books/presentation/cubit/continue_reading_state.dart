import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/features/books/models/user_book.dart';

class ContinueReadingState extends Equatable {
  const ContinueReadingState({
    this.viewStatus = ViewStatus.initial,
    this.books = const [],
    this.message,
  });

  final ViewStatus viewStatus;
  final List<UserBook> books;
  final String? message;

  bool get hasBooks => books.isNotEmpty;

  ContinueReadingState copyWith({
    ViewStatus? viewStatus,
    List<UserBook>? books,
    String? message,
    bool clearMessage = false,
  }) {
    return ContinueReadingState(
      viewStatus: viewStatus ?? this.viewStatus,
      books: books ?? this.books,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [viewStatus, books, message];
}
