import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/features/books/models/book_summary.dart';
import 'package:margalia_app/src/features/books/models/reading_progress.dart';

enum UserBookStatus { reading, completed, wishlist }

class UserBook extends Equatable {
  const UserBook({
    required this.id,
    required this.status,
    required this.startedAt,
    required this.book,
    this.progress,
  });

  factory UserBook.fromJson(Map<String, dynamic> json) {
    return UserBook(
      id: json['id'] as String,
      status: _parseStatus(json['status'] as String?),
      startedAt: DateTime.parse(json['startedAt'] as String),
      book: BookSummary.fromJson(json['book'] as Map<String, dynamic>),
      progress: json['progress'] != null
          ? ReadingProgress.fromJson(json['progress'] as Map<String, dynamic>)
          : null,
    );
  }

  final String id;
  final UserBookStatus status;
  final DateTime startedAt;
  final BookSummary book;
  final ReadingProgress? progress;

  static UserBookStatus _parseStatus(String? value) {
    switch (value) {
      case 'COMPLETED':
        return UserBookStatus.completed;
      case 'WISHLIST':
        return UserBookStatus.wishlist;
      default:
        return UserBookStatus.reading;
    }
  }

  @override
  List<Object?> get props => [id, status, startedAt, book, progress];
}
