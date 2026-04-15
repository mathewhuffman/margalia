import 'package:equatable/equatable.dart';

class ThoughtAuthor extends Equatable {
  const ThoughtAuthor({required this.id, required this.name, this.avatarUrl});

  factory ThoughtAuthor.fromJson(Map<String, dynamic> json) {
    return ThoughtAuthor(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Reader',
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  final String id;
  final String name;
  final String? avatarUrl;

  @override
  List<Object?> get props => [id, name, avatarUrl];
}
