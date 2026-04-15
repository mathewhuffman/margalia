import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/features/books/models/user_book.dart';

class UserBookCollectionPage extends Equatable {
  const UserBookCollectionPage({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.hasMore,
    this.nextPage,
  });

  factory UserBookCollectionPage.fromJson(Map<String, dynamic> json) {
    return UserBookCollectionPage(
      items: (json['items'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(UserBook.fromJson)
          .toList(growable: false),
      page: json['page'] as int,
      limit: json['limit'] as int,
      total: json['total'] as int,
      hasMore: json['hasMore'] as bool? ?? false,
      nextPage: json['nextPage'] as int?,
    );
  }

  final List<UserBook> items;
  final int page;
  final int limit;
  final int total;
  final bool hasMore;
  final int? nextPage;

  @override
  List<Object?> get props => [items, page, limit, total, hasMore, nextPage];
}
