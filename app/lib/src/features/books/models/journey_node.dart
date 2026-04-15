import 'package:equatable/equatable.dart';

enum JourneyNodeType { chapter, book }

class JourneyNode extends Equatable {
  const JourneyNode({
    required this.id,
    required this.type,
    required this.title,
    this.subtitle,
    this.chapterId,
    this.number,
    this.pageStart,
    this.pageEnd,
  });

  factory JourneyNode.fromJson(Map<String, dynamic> json) {
    return JourneyNode(
      id: json['id'] as String,
      type: _parseType(json['type'] as String?),
      title: json['title'] as String,
      subtitle: json['subtitle'] as String?,
      chapterId: json['chapterId'] as String?,
      number: _parseInt(json['number']),
      pageStart: _parseInt(json['pageStart']),
      pageEnd: _parseInt(json['pageEnd']),
    );
  }

  final String id;
  final JourneyNodeType type;
  final String title;
  final String? subtitle;
  final String? chapterId;
  final int? number;
  final int? pageStart;
  final int? pageEnd;

  static JourneyNodeType _parseType(String? value) {
    return value == 'chapter' ? JourneyNodeType.chapter : JourneyNodeType.book;
  }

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
    type,
    title,
    subtitle,
    chapterId,
    number,
    pageStart,
    pageEnd,
  ];
}
