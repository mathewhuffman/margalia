import 'package:equatable/equatable.dart';

class CurrentChapterInfo extends Equatable {
  const CurrentChapterInfo({
    required this.id,
    required this.number,
    required this.title,
  });

  factory CurrentChapterInfo.fromJson(Map<String, dynamic> json) {
    return CurrentChapterInfo(
      id: json['id'] as String,
      number: json['number'] as int,
      title: json['title'] as String,
    );
  }

  final String id;
  final int number;
  final String title;

  @override
  List<Object?> get props => [id, number, title];
}

class ReadingProgress extends Equatable {
  const ReadingProgress({
    this.currentChapterId,
    this.currentChapter,
    this.currentPage,
    required this.progressPercent,
    required this.startedAt,
    required this.lastReadAt,
  });

  factory ReadingProgress.fromJson(Map<String, dynamic> json) {
    return ReadingProgress(
      currentChapterId: json['currentChapterId'] as String?,
      currentChapter: json['currentChapter'] != null
          ? CurrentChapterInfo.fromJson(
              json['currentChapter'] as Map<String, dynamic>,
            )
          : null,
      currentPage: json['currentPage'] as int?,
      progressPercent: (json['progressPercent'] as num).toDouble(),
      startedAt: DateTime.parse(json['startedAt'] as String),
      lastReadAt: DateTime.parse(json['lastReadAt'] as String),
    );
  }

  final String? currentChapterId;
  final CurrentChapterInfo? currentChapter;
  final int? currentPage;
  final double progressPercent;
  final DateTime startedAt;
  final DateTime lastReadAt;

  @override
  List<Object?> get props => [
    currentChapterId,
    currentChapter,
    currentPage,
    progressPercent,
    startedAt,
    lastReadAt,
  ];
}
