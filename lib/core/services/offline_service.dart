// File: lib/core/services/offline_service.dart
// ─────────────────────────────────────────────────────

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/content_block_model.dart';
import '../models/offline_novel_model.dart';
import '../models/story_model.dart';

class OfflineStoryModel {
  final String id;
  final String title;
  final String? description;
  final String? authorName;
  final String? publicCode;
  final String? coverUrl;
  final List<ContentBlockModel> contentBlocks;
  final DateTime savedAt;

  OfflineStoryModel({
    required this.id,
    required this.title,
    this.description,
    this.authorName,
    this.publicCode,
    this.coverUrl,
    this.contentBlocks = const [],
    required this.savedAt,
  });

  StoryModel toStoryModel() {
    return StoryModel(
      id: id,
      authorId: '',
      title: title,
      description: description ?? '',
      authorName: authorName,
      publicCode: publicCode,
      coverUrl: coverUrl,
      contentBlocks: contentBlocks,
      createdAt: savedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'author_name': authorName,
        'public_code': publicCode,
        'cover_url': coverUrl,
        'content_blocks': contentBlocks.map((e) => e.toJson()).toList(),
        'saved_at': savedAt.toIso8601String(),
      };

  factory OfflineStoryModel.fromJson(Map<String, dynamic> json) {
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
    return OfflineStoryModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      authorName: json['author_name'] as String?,
      publicCode: json['public_code'] as String?,
      coverUrl: json['cover_url'] as String?,
      contentBlocks: blocks,
      savedAt: DateTime.tryParse(json['saved_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class OfflineService {
  static const _storiesIndexKey = 'offline_stories_v2';
  static const _novelsIndexKey = 'offline_novels_v2';

  Future<Directory> _dir() async {
    final root = await getApplicationDocumentsDirectory();
    final d = Directory('${root.path}/offline_content_v2');
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  // ================= STORIES =================

  Future<void> saveStory(StoryModel story) async {
    final item = OfflineStoryModel(
      id: story.id,
      title: story.title,
      description: story.description.isNotEmpty ? story.description : null,
      authorName: story.authorName,
      publicCode: story.publicCode,
      coverUrl: story.coverUrl,
      contentBlocks: story.contentBlocks,
      savedAt: DateTime.now(),
    );

    final d = await _dir();
    final f = File('${d.path}/story_${story.id}.json');
    await f.writeAsString(jsonEncode(item.toJson()));

    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_storiesIndexKey) ?? [];
    if (!ids.contains(story.id)) {
      ids.insert(0, story.id);
      await prefs.setStringList(_storiesIndexKey, ids);
    }
  }

  Future<List<OfflineStoryModel>> getOfflineStories() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_storiesIndexKey) ?? [];
    final d = await _dir();
    final list = <OfflineStoryModel>[];

    for (final id in ids) {
      final f = File('${d.path}/story_$id.json');
      if (await f.exists()) {
        try {
          list.add(
            OfflineStoryModel.fromJson(
              jsonDecode(await f.readAsString()) as Map<String, dynamic>,
            ),
          );
        } catch (_) {}
      }
    }
    return list;
  }

  Future<OfflineStoryModel?> getOfflineStory(String id) async {
    final d = await _dir();
    final f = File('${d.path}/story_$id.json');
    if (!await f.exists()) return null;
    try {
      return OfflineStoryModel.fromJson(
        jsonDecode(await f.readAsString()) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  // ================= NOVELS (SMART UPDATE) =================

  Future<void> saveNovelWithEpisodes({
    required String novelId,
    required String title,
    required String description,
    String? authorName,
    String? coverUrl,
    String? publicCode,
    List<OfflineEpisodeModel> newEpisodes = const [],
  }) async {
    final d = await _dir();
    final f = File('${d.path}/novel_$novelId.json');

    OfflineNovelModel? existing;
    if (await f.exists()) {
      try {
        existing = OfflineNovelModel.fromJson(
          jsonDecode(await f.readAsString()) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    final episodes = List<OfflineEpisodeModel>.from(existing?.episodes ?? []);
    for (final newEp in newEpisodes) {
      episodes.removeWhere((e) => e.id == newEp.id);
      episodes.add(newEp);
    }
    episodes.sort((a, b) => a.chapterNumber.compareTo(b.chapterNumber));

    final item = OfflineNovelModel(
      id: novelId,
      title: title,
      description: description,
      authorName: authorName ?? existing?.authorName,
      coverUrl: coverUrl ?? existing?.coverUrl,
      publicCode: publicCode ?? existing?.publicCode,
      episodes: episodes,
    );

    await f.writeAsString(jsonEncode(item.toJson()));

    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_novelsIndexKey) ?? [];
    if (!ids.contains(novelId)) {
      ids.insert(0, novelId);
      await prefs.setStringList(_novelsIndexKey, ids);
    }
  }

  Future<List<OfflineNovelModel>> getOfflineNovels() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_novelsIndexKey) ?? [];
    final d = await _dir();
    final list = <OfflineNovelModel>[];

    for (final id in ids) {
      final f = File('${d.path}/novel_$id.json');
      if (await f.exists()) {
        try {
          list.add(
            OfflineNovelModel.fromJson(
              jsonDecode(await f.readAsString()) as Map<String, dynamic>,
            ),
          );
        } catch (_) {}
      }
    }
    return list;
  }

  Future<OfflineNovelModel?> getOfflineNovel(String id) async {
    final d = await _dir();
    final f = File('${d.path}/novel_$id.json');
    if (!await f.exists()) return null;
    try {
      return OfflineNovelModel.fromJson(
        jsonDecode(await f.readAsString()) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<bool> isNovelDownloaded(String novelId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_novelsIndexKey) ?? [];
    return ids.contains(novelId);
  }

  Future<bool> isEpisodeDownloaded(String novelId, String episodeId) async {
    final novel = await getOfflineNovel(novelId);
    if (novel == null) return false;
    return novel.episodes.any((e) => e.id == episodeId);
  }

  /// Compatibility for reader: story id or ep_<id>
  Future<bool> isDownloaded(String id) async {
    if (id.startsWith('ep_')) {
      final episodeId = id.substring(3);
      final novels = await getOfflineNovels();
      return novels.any((n) => n.episodes.any((e) => e.id == episodeId));
    }
    final story = await getOfflineStory(id);
    return story != null;
  }

  Future<void> removeNovel(String novelId) async {
    final d = await _dir();
    final f = File('${d.path}/novel_$novelId.json');
    if (await f.exists()) await f.delete();
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_novelsIndexKey) ?? [];
    ids.remove(novelId);
    await prefs.setStringList(_novelsIndexKey, ids);
  }

  Future<void> removeStory(String storyId) async {
    final d = await _dir();
    final f = File('${d.path}/story_$storyId.json');
    if (await f.exists()) await f.delete();
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_storiesIndexKey) ?? [];
    ids.remove(storyId);
    await prefs.setStringList(_storiesIndexKey, ids);
  }

  Future<void> remove(String id) async {
    if (id.startsWith('ep_')) {
      // remove episode from all novels that contain it
      final episodeId = id.substring(3);
      final novels = await getOfflineNovels();
      for (final n in novels) {
        if (n.episodes.any((e) => e.id == episodeId)) {
          final remaining =
              n.episodes.where((e) => e.id != episodeId).toList();
          if (remaining.isEmpty) {
            await removeNovel(n.id);
          } else {
            await saveNovelWithEpisodes(
              novelId: n.id,
              title: n.title,
              description: n.description,
              authorName: n.authorName,
              coverUrl: n.coverUrl,
              publicCode: n.publicCode,
              newEpisodes: remaining,
            );
            // overwrite with only remaining - clear first by writing directly
            final d = await _dir();
            final f = File('${d.path}/novel_${n.id}.json');
            final item = OfflineNovelModel(
              id: n.id,
              title: n.title,
              description: n.description,
              authorName: n.authorName,
              coverUrl: n.coverUrl,
              publicCode: n.publicCode,
              episodes: remaining,
            );
            await f.writeAsString(jsonEncode(item.toJson()));
          }
        }
      }
      return;
    }
    await removeStory(id);
  }

  Future<void> clearAll() async {
    final d = await _dir();
    if (await d.exists()) {
      await d.delete(recursive: true);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storiesIndexKey);
    await prefs.remove(_novelsIndexKey);
  }
}
