import 'package:equatable/equatable.dart';

class BookSummary extends Equatable {
  const BookSummary({
    required this.id,
    required this.title,
    required this.author,
    required this.hasChapters,
    this.coverUrl,
    this.publishedYear,
  });

  factory BookSummary.fromJson(Map<String, dynamic> json) {
    return BookSummary(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      hasChapters: json['hasChapters'] as bool? ?? false,
      coverUrl: json['coverUrl'] as String?,
      publishedYear: _parseInt(json['publishedYear']),
    );
  }

  final String id;
  final String title;
  final String author;
  final bool hasChapters;
  final String? coverUrl;
  final int? publishedYear;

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
  List<Object?> get props => [
    id,
    title,
    author,
    hasChapters,
    coverUrl,
    publishedYear,
  ];
}
