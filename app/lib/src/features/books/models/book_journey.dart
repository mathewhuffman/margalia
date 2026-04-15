import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/features/books/models/journey_node.dart';

enum JourneyMode { chapter, book }

class BookJourney extends Equatable {
  const BookJourney({required this.mode, required this.nodes});

  factory BookJourney.fromJson(Map<String, dynamic> json) {
    final nodes = (json['nodes'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(JourneyNode.fromJson)
        .toList(growable: false);

    return BookJourney(mode: _parseMode(json['mode'] as String?), nodes: nodes);
  }

  final JourneyMode mode;
  final List<JourneyNode> nodes;

  bool get isChapterMode => mode == JourneyMode.chapter;

  static JourneyMode _parseMode(String? value) {
    return value == 'chapter' ? JourneyMode.chapter : JourneyMode.book;
  }

  @override
  List<Object?> get props => [mode, nodes];
}
