// File: lib/core/models/video_model.dart
// ─────────────────────────────────────────────────────

class VideoModel {
  final String id;
  final String authorId;
  final String title;
  final String description;
  final String? category;
  final List<String> tags;
  final String videoUrl;
  final String? thumbnailUrl;
  final String? publicCode;
  final int durationSeconds;
  final String? seriesId;
  final String? seriesTitle;
  final int partNumber;
  final int viewCount;
  final int reactionCount;
  final int commentCount;
  final int saveCount;
  final bool isPublished;
  final bool isDraft;
  final DateTime createdAt;
  final DateTime? updatedAt;

  final String? authorName;
  final String? authorNickname;
  final String? authorAvatar;
  final int authorFollowerCount;

  const VideoModel({
    required this.id,
    required this.authorId,
    this.title = '',
    this.description = '',
    this.category,
    this.tags = const [],
    required this.videoUrl,
    this.thumbnailUrl,
    this.publicCode,
    this.durationSeconds = 0,
    this.seriesId,
    this.seriesTitle,
    this.partNumber = 1,
    this.viewCount = 0,
    this.reactionCount = 0,
    this.commentCount = 0,
    this.saveCount = 0,
    this.isPublished = true,
    this.isDraft = false,
    required this.createdAt,
    this.updatedAt,
    this.authorName,
    this.authorNickname,
    this.authorAvatar,
    this.authorFollowerCount = 0,
  });

  bool get isSeries => seriesId != null && seriesId!.isNotEmpty;

  String get displayNickname =>
      (authorNickname != null && authorNickname!.trim().isNotEmpty)
          ? authorNickname!.trim()
          : '';

  bool get hasNickname => displayNickname.isNotEmpty;

  String get displayTitle {
    if (title.trim().isNotEmpty) return title.trim();
    if (description.trim().isNotEmpty) {
      final d = description.trim();
      return d.length > 60 ? '${d.substring(0, 60)}…' : d;
    }
    return '';
  }

  String displayTitleOr(String fallback) {
    final t = displayTitle;
    return t.isNotEmpty ? t : fallback;
  }

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    final tagsRaw = json['tags'];
    List<String> tags = [];
    if (tagsRaw is List) {
      tags = tagsRaw.map((e) => e.toString()).toList();
    }

    return VideoModel(
      id: json['id'] as String? ?? '',
      authorId: json['author_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String?,
      tags: tags,
      videoUrl: json['video_url'] as String? ?? '',
      thumbnailUrl: json['thumbnail_url'] as String?,
      publicCode: json['public_code'] as String?,
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      seriesId: json['series_id'] as String?,
      seriesTitle: json['series_title'] as String?,
      partNumber: (json['part_number'] as num?)?.toInt() ?? 1,
      viewCount: (json['view_count'] as num?)?.toInt() ?? 0,
      reactionCount: (json['reaction_count'] as num?)?.toInt() ?? 0,
      commentCount: (json['comment_count'] as num?)?.toInt() ?? 0,
      saveCount: (json['save_count'] as num?)?.toInt() ?? 0,
      isPublished: json['is_published'] as bool? ?? true,
      isDraft: json['is_draft'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      authorName: json['author_name'] as String?,
      authorNickname: json['author_nickname'] as String?,
      authorAvatar: json['author_avatar'] as String?,
      authorFollowerCount:
          (json['author_follower_count'] as num?)?.toInt() ??
              (json['follower_count'] as num?)?.toInt() ??
              0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author_id': authorId,
      'title': title,
      'description': description,
      'category': category,
      'tags': tags,
      'video_url': videoUrl,
      'thumbnail_url': thumbnailUrl,
      'public_code': publicCode,
      'duration_seconds': durationSeconds,
      'series_id': seriesId,
      'series_title': seriesTitle,
      'part_number': partNumber,
      'view_count': viewCount,
      'reaction_count': reactionCount,
      'comment_count': commentCount,
      'save_count': saveCount,
      'is_published': isPublished,
      'is_draft': isDraft,
    };
  }

  VideoModel copyWith({
    String? id,
    String? authorId,
    String? title,
    String? description,
    String? category,
    List<String>? tags,
    String? videoUrl,
    String? thumbnailUrl,
    String? publicCode,
    int? durationSeconds,
    String? seriesId,
    String? seriesTitle,
    int? partNumber,
    int? viewCount,
    int? reactionCount,
    int? commentCount,
    int? saveCount,
    bool? isPublished,
    bool? isDraft,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? authorName,
    String? authorNickname,
    String? authorAvatar,
    int? authorFollowerCount,
  }) {
    return VideoModel(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      videoUrl: videoUrl ?? this.videoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      publicCode: publicCode ?? this.publicCode,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      seriesId: seriesId ?? this.seriesId,
      seriesTitle: seriesTitle ?? this.seriesTitle,
      partNumber: partNumber ?? this.partNumber,
      viewCount: viewCount ?? this.viewCount,
      reactionCount: reactionCount ?? this.reactionCount,
      commentCount: commentCount ?? this.commentCount,
      saveCount: saveCount ?? this.saveCount,
      isPublished: isPublished ?? this.isPublished,
      isDraft: isDraft ?? this.isDraft,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      authorName: authorName ?? this.authorName,
      authorNickname: authorNickname ?? this.authorNickname,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      authorFollowerCount: authorFollowerCount ?? this.authorFollowerCount,
    );
  }
}