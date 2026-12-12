// File: lib/core/models/offline_novel_model.dart
// ─────────────────────────────────────────────────────

import 'content_block_model.dart';

class OfflineNovelModel {
  final String id;
  final String title;
  final String description;
  final String? authorName;
  final String? coverUrl;
  final String? publicCode;
  final List<OfflineEpisodeModel> episodes;

  OfflineNovelModel({
    required this.id,
    required this.title,
    required this.description,
    this.authorName,
    this.coverUrl,
    this.publicCode,
    this.episodes = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'author_name': authorName,
        'cover_url': coverUrl,
        'public_code': publicCode,
        'episodes': episodes.map((e) => e.toJson()).toList(),
      };

  factory OfflineNovelModel.fromJson(Map<String, dynamic> json) {
    return OfflineNovelModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      authorName: json['author_name'] as String?,
      coverUrl: json['cover_url'] as String?,
      publicCode: json['public_code'] as String?,
      episodes: (json['episodes'] as List? ?? [])
          .whereType<Map>()
          .map((e) => OfflineEpisodeModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class OfflineEpisodeModel {
  final String id;
  final int chapterNumber;
  final String title;
  final List<ContentBlockModel> contentBlocks;
  final String? publicCode;

  OfflineEpisodeModel({
    required this.id,
    required this.chapterNumber,
    required this.title,
    this.contentBlocks = const [],
    this.publicCode,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'chapter_number': chapterNumber,
        'title': title,
        'content_blocks': contentBlocks.map((e) => e.toJson()).toList(),
        'public_code': publicCode,
      };

  factory OfflineEpisodeModel.fromJson(Map<String, dynamic> json) {
    final blocks = <ContentBlockModel>[];
    final raw = json['content_blocks'];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          blocks.add(
            ContentBlockModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }
    return OfflineEpisodeModel(
      id: json['id'] as String? ?? '',
      chapterNumber: (json['chapter_number'] as num?)?.toInt() ?? 1,
      title: json['title'] as String? ?? '',
      contentBlocks: blocks,
      publicCode: json['public_code'] as String?,
    );
  }
}
