import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/features/books/models/book_journey.dart';
import 'package:margalia_app/src/features/books/models/book_summary.dart';
import 'package:margalia_app/src/features/books/models/chapter_summary.dart';

class BookDetail extends Equatable {
  const BookDetail({
    required this.id,
    required this.title,
    required this.author,
    required this.hasChapters,
    required this.chapters,
    required this.journey,
    this.coverUrl,
    this.description,
    this.publishedYear,
  });

  factory BookDetail.fromJson(Map<String, dynamic> json) {
    return BookDetail(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      hasChapters: json['hasChapters'] as bool? ?? false,
      coverUrl: json['coverUrl'] as String?,
      description: json['description'] as String?,
      publishedYear: BookSummary.fromJson(json).publishedYear,
      chapters: (json['chapters'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ChapterSummary.fromJson)
          .toList(growable: false),
      journey: BookJourney.fromJson(
        (json['journey'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }

  final String id;
  final String title;
  final String author;
  final bool hasChapters;
  final String? coverUrl;
  final String? description;
  final int? publishedYear;
  final List<ChapterSummary> chapters;
  final BookJourney journey;

  @override
  List<Object?> get props => [
    id,
    title,
    author,
    hasChapters,
    coverUrl,
    description,
    publishedYear,
    chapters,
    journey,
  ];
}
