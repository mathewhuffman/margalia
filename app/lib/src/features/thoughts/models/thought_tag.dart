import 'package:equatable/equatable.dart';

enum ThoughtTagType {
  emotion,
  theme;

  factory ThoughtTagType.fromApi(String? value) {
    switch (value) {
      case 'THEME':
        return ThoughtTagType.theme;
      default:
        return ThoughtTagType.emotion;
    }
  }

  String get apiValue {
    switch (this) {
      case ThoughtTagType.emotion:
        return 'EMOTION';
      case ThoughtTagType.theme:
        return 'THEME';
    }
  }

  String get label {
    switch (this) {
      case ThoughtTagType.emotion:
        return 'Emotion';
      case ThoughtTagType.theme:
        return 'Theme';
    }
  }
}

class ThoughtTag extends Equatable {
  const ThoughtTag({
    required this.id,
    required this.type,
    required this.label,
  });

  factory ThoughtTag.fromJson(Map<String, dynamic> json) {
    return ThoughtTag(
      id: json['id'] as String,
      type: ThoughtTagType.fromApi(json['type'] as String?),
      label: json['label'] as String? ?? '',
    );
  }

  final String id;
  final ThoughtTagType type;
  final String label;

  @override
  List<Object?> get props => [id, type, label];
}
