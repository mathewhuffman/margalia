import 'package:equatable/equatable.dart';

class ChapterSummary extends Equatable {
  const ChapterSummary({
    required this.id,
    required this.number,
    required this.title,
    this.pageStart,
    this.pageEnd,
  });

  factory ChapterSummary.fromJson(Map<String, dynamic> json) {
    return ChapterSummary(
      id: json['id'] as String,
      number: _parseInt(json['number']) ?? 0,
      title: json['title'] as String,
      pageStart: _parseInt(json['pageStart']),
      pageEnd: _parseInt(json['pageEnd']),
    );
  }

  final String id;
  final int number;
  final String title;
  final int? pageStart;
  final int? pageEnd;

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
  List<Object?> get props => [id, number, title, pageStart, pageEnd];
}
