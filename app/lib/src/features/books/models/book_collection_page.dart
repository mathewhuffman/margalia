import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/features/books/models/book_summary.dart';

class BookCollectionPage extends Equatable {
  const BookCollectionPage({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.hasMore,
    this.nextPage,
  });

  factory BookCollectionPage.fromJson(Map<String, dynamic> json) {
    return BookCollectionPage(
      items: (json['items'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(BookSummary.fromJson)
          .toList(growable: false),
      page: _parseInt(json['page']) ?? 1,
      limit: _parseInt(json['limit']) ?? 0,
      total: _parseInt(json['total']) ?? 0,
      hasMore: json['hasMore'] as bool? ?? false,
      nextPage: _parseInt(json['nextPage']),
    );
  }

  final List<BookSummary> items;
  final int page;
  final int limit;
  final int total;
  final bool hasMore;
  final int? nextPage;

  static int? _parseInt(Object? value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse('$value');
  }

  @override
  List<Object?> get props => [items, page, limit, total, hasMore, nextPage];
}
