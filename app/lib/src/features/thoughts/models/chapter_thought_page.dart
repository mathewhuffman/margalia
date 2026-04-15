import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/features/thoughts/models/chapter_thought.dart';

class ChapterThoughtPage extends Equatable {
  const ChapterThoughtPage({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.hasMore,
    required this.nextPage,
  });

  factory ChapterThoughtPage.fromJson(Map<String, dynamic> json) {
    return ChapterThoughtPage(
      items: (json['items'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ChapterThought.fromJson)
          .toList(growable: false),
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? 20,
      total: json['total'] as int? ?? 0,
      hasMore: json['hasMore'] as bool? ?? false,
      nextPage: json['nextPage'] as int?,
    );
  }

  final List<ChapterThought> items;
  final int page;
  final int limit;
  final int total;
  final bool hasMore;
  final int? nextPage;

  @override
  List<Object?> get props => [items, page, limit, total, hasMore, nextPage];
}
