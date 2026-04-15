import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/features/books/models/chapter_summary.dart';
import 'package:margalia_app/src/features/thoughts/models/thought_author.dart';
import 'package:margalia_app/src/features/thoughts/models/thought_highlight.dart';
import 'package:margalia_app/src/features/thoughts/models/thought_media.dart';
import 'package:margalia_app/src/features/thoughts/models/thought_tag.dart';
import 'package:margalia_app/src/features/thoughts/models/thought_types.dart';

class ThoughtVisibilityTargets extends Equatable {
  const ThoughtVisibilityTargets({
    this.userIds = const [],
    this.clubIds = const [],
  });

  factory ThoughtVisibilityTargets.fromJson(Map<String, dynamic>? json) {
    return ThoughtVisibilityTargets(
      userIds: (json?['userIds'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
      clubIds: (json?['clubIds'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
    );
  }

  final List<String> userIds;
  final List<String> clubIds;

  @override
  List<Object?> get props => [userIds, clubIds];
}

class ChapterThought extends Equatable {
  const ChapterThought({
    required this.id,
    required this.bookId,
    required this.text,
    required this.visibilityType,
    required this.visibilityTargets,
    required this.createdAt,
    required this.author,
    required this.mediaCount,
    required this.highlightCount,
    required this.tagCount,
    this.chapterId,
    this.pageNumber,
    this.chapter,
    this.media = const [],
    this.highlights = const [],
    this.tags = const [],
  });

  factory ChapterThought.fromJson(Map<String, dynamic> json) {
    return ChapterThought(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      chapterId: json['chapterId'] as String?,
      pageNumber: json['pageNumber'] as int?,
      text: json['text'] as String? ?? '',
      visibilityType: ThoughtVisibilityType.fromApi(
        json['visibilityType'] as String?,
      ),
      visibilityTargets: ThoughtVisibilityTargets.fromJson(
        json['visibilityTargets'] as Map<String, dynamic>?,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      author: ThoughtAuthor.fromJson(json['author'] as Map<String, dynamic>),
      chapter: json['chapter'] is Map<String, dynamic>
          ? ChapterSummary.fromJson(json['chapter'] as Map<String, dynamic>)
          : null,
      mediaCount: json['mediaCount'] as int? ?? 0,
      highlightCount: json['highlightCount'] as int? ?? 0,
      tagCount: json['tagCount'] as int? ?? 0,
      media: (json['media'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ThoughtMedia.fromJson)
          .toList(growable: false),
      highlights: (json['highlights'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ThoughtHighlight.fromJson)
          .toList(growable: false),
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ThoughtTag.fromJson)
          .toList(growable: false),
    );
  }

  final String id;
  final String bookId;
  final String? chapterId;
  final int? pageNumber;
  final String text;
  final ThoughtVisibilityType visibilityType;
  final ThoughtVisibilityTargets visibilityTargets;
  final DateTime createdAt;
  final ThoughtAuthor author;
  final ChapterSummary? chapter;
  final int mediaCount;
  final int highlightCount;
  final int tagCount;
  final List<ThoughtMedia> media;
  final List<ThoughtHighlight> highlights;
  final List<ThoughtTag> tags;

  @override
  List<Object?> get props => [
    id,
    bookId,
    chapterId,
    pageNumber,
    text,
    visibilityType,
    visibilityTargets,
    createdAt,
    author,
    chapter,
    mediaCount,
    highlightCount,
    tagCount,
    media,
    highlights,
    tags,
  ];
}
