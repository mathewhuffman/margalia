import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:margalia_app/src/features/thoughts/data/thoughts_failure.dart';
import 'package:margalia_app/src/features/thoughts/models/chapter_thought.dart';
import 'package:margalia_app/src/features/thoughts/models/chapter_thought_page.dart';
import 'package:margalia_app/src/features/thoughts/models/media_upload_instruction.dart';
import 'package:margalia_app/src/features/thoughts/models/thought_tag.dart';
import 'package:margalia_app/src/features/thoughts/models/thought_types.dart';

class ThoughtMediaDraft {
  const ThoughtMediaDraft({
    required this.mediaType,
    required this.storageKey,
    this.fileName,
    this.contentType,
  });

  final ThoughtMediaType mediaType;
  final String storageKey;
  final String? fileName;
  final String? contentType;
}

class ThoughtHighlightDraft {
  const ThoughtHighlightDraft({
    required this.text,
    this.startIndex,
    this.endIndex,
  });

  final String text;
  final int? startIndex;
  final int? endIndex;
}

class ThoughtTagDraft {
  const ThoughtTagDraft({
    required this.type,
    required this.label,
  });

  final ThoughtTagType type;
  final String label;
}

class ThoughtsRepository {
  ThoughtsRepository({required Dio dio}) : _dio = dio, _uploadDio = Dio();

  final Dio _dio;
  final Dio _uploadDio;

  Future<ChapterThoughtPage> getThoughts(
    String bookId, {
    String? chapterId,
    int page = 1,
    int limit = 20,
    bool includeMedia = true,
    bool includeHighlights = true,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/books/$bookId/thoughts',
        queryParameters: <String, dynamic>{
          'chapterId': ?chapterId,
          'page': page,
          'limit': limit,
          'includeMedia': includeMedia,
          'includeHighlights': includeHighlights,
        },
      );

      final data = response.data;
      if (data == null) {
        throw const ThoughtsFailure(
          'The server returned an empty thoughts response.',
        );
      }

      return ChapterThoughtPage.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioException(
        error,
        fallbackMessage: 'We could not load thoughts for this book right now.',
      );
    }
  }

  Future<MediaUploadInstruction> createMediaUploadInstruction(
    String bookId, {
    required ThoughtMediaType mediaType,
    required String fileName,
    required String contentType,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/books/$bookId/thoughts/media/presign',
        data: <String, dynamic>{
          'mediaType': mediaType.apiValue,
          'fileName': fileName,
          'contentType': contentType,
        },
      );

      final data = response.data;
      if (data == null) {
        throw const ThoughtsFailure(
          'The server returned an empty media upload response.',
        );
      }

      return MediaUploadInstruction.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioException(
        error,
        fallbackMessage: 'We could not prepare a media upload right now.',
      );
    }
  }

  Future<void> uploadBinary({
    required MediaUploadInstruction instruction,
    required Uint8List bytes,
  }) async {
    try {
      await _uploadDio.putUri(
        Uri.parse(instruction.uploadUrl),
        data: bytes,
        options: Options(
          method: instruction.method,
          headers: <String, dynamic>{
            ...instruction.headers,
            Headers.contentLengthHeader: bytes.length,
          },
          responseType: ResponseType.plain,
          validateStatus: (status) =>
              status != null && status >= 200 && status < 300,
        ),
      );
    } on DioException catch (error) {
      throw _mapDioException(
        error,
        fallbackMessage:
            'We could not upload that attachment right now. Try another image or try again in a moment.',
      );
    }
  }

  Future<ChapterThought> createThought(
    String bookId, {
    String? chapterId,
    int? pageNumber,
    required String text,
    required ThoughtVisibilityType visibilityType,
    List<String> targetUserIds = const [],
    List<String> targetClubIds = const [],
    List<ThoughtMediaDraft> media = const [],
    List<ThoughtHighlightDraft> highlights = const [],
    List<ThoughtTagDraft> tags = const [],
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/books/$bookId/thoughts',
        data: <String, dynamic>{
          'chapterId': ?chapterId,
          'pageNumber': ?pageNumber,
          'text': text,
          'visibilityType': visibilityType.apiValue,
          'visibilityTargets': <String, dynamic>{
            if (targetUserIds.isNotEmpty) 'userIds': targetUserIds,
            if (targetClubIds.isNotEmpty) 'clubIds': targetClubIds,
          },
          'media': media
              .map(
                (item) => <String, dynamic>{
                  'mediaType': item.mediaType.apiValue,
                  'storageKey': item.storageKey,
                  'fileName': ?item.fileName,
                  'contentType': ?item.contentType,
                },
              )
              .toList(growable: false),
          'highlights': highlights
              .map(
                (item) => <String, dynamic>{
                  'text': item.text,
                  'startIndex': ?item.startIndex,
                  'endIndex': ?item.endIndex,
                },
              )
              .toList(growable: false),
          'tags': tags
              .map(
                (item) => <String, dynamic>{
                  'type': item.type.apiValue,
                  'label': item.label,
                },
              )
              .toList(growable: false),
        },
      );

      final data = response.data;
      if (data == null) {
        throw const ThoughtsFailure('Could not create the thought.');
      }

      return ChapterThought.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioException(
        error,
        fallbackMessage: 'We could not publish this thought right now.',
      );
    }
  }

  ThoughtsFailure _mapDioException(
    DioException error, {
    required String fallbackMessage,
  }) {
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const ThoughtsFailure(
        'We could not reach Margalia right now. Check your connection and try again.',
      );
    }

    final data = error.response?.data;

    if (data is Map<String, dynamic>) {
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        return ThoughtsFailure(message);
      }

      if (message is List) {
        final joined = message.whereType<String>().join('\n');

        if (joined.isNotEmpty) {
          return ThoughtsFailure(joined);
        }
      }
    }

    return ThoughtsFailure(fallbackMessage);
  }
}
