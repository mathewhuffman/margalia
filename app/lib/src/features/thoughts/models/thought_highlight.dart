import 'package:equatable/equatable.dart';

class ThoughtHighlight extends Equatable {
  const ThoughtHighlight({
    required this.id,
    required this.text,
    this.startIndex,
    this.endIndex,
  });

  factory ThoughtHighlight.fromJson(Map<String, dynamic> json) {
    return ThoughtHighlight(
      id: json['id'] as String,
      text: json['text'] as String? ?? '',
      startIndex: json['startIndex'] as int?,
      endIndex: json['endIndex'] as int?,
    );
  }

  final String id;
  final String text;
  final int? startIndex;
  final int? endIndex;

  @override
  List<Object?> get props => [id, text, startIndex, endIndex];
}
