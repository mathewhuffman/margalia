import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/features/thoughts/models/thought_types.dart';

class ThoughtMedia extends Equatable {
  const ThoughtMedia({
    required this.id,
    required this.type,
    required this.storageKey,
    this.fileName,
    this.contentType,
    this.url,
  });

  factory ThoughtMedia.fromJson(Map<String, dynamic> json) {
    return ThoughtMedia(
      id: json['id'] as String,
      type: ThoughtMediaType.fromApi(json['type'] as String?),
      storageKey: json['storageKey'] as String? ?? '',
      fileName: json['fileName'] as String?,
      contentType: json['contentType'] as String?,
      url: json['url'] as String?,
    );
  }

  final String id;
  final ThoughtMediaType type;
  final String storageKey;
  final String? fileName;
  final String? contentType;
  final String? url;

  @override
  List<Object?> get props => [id, type, storageKey, fileName, contentType, url];
}
