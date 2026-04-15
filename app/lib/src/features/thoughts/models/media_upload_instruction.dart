import 'package:equatable/equatable.dart';

class MediaUploadInstruction extends Equatable {
  const MediaUploadInstruction({
    required this.provider,
    required this.method,
    required this.storageKey,
    required this.uploadUrl,
    required this.headers,
    required this.expiresAt,
  });

  factory MediaUploadInstruction.fromJson(Map<String, dynamic> json) {
    return MediaUploadInstruction(
      provider: json['provider'] as String? ?? 'S3',
      method: json['method'] as String? ?? 'PUT',
      storageKey: json['storageKey'] as String,
      uploadUrl: json['uploadUrl'] as String,
      headers: (json['headers'] as Map<String, dynamic>? ?? const {}).map(
        (key, value) => MapEntry(key, value.toString()),
      ),
      expiresAt:
          DateTime.tryParse(json['expiresAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  final String provider;
  final String method;
  final String storageKey;
  final String uploadUrl;
  final Map<String, String> headers;
  final DateTime expiresAt;

  @override
  List<Object?> get props => [
    provider,
    method,
    storageKey,
    uploadUrl,
    headers,
    expiresAt,
  ];
}
