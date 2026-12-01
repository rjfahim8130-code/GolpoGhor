// lib/core/services/bookmark_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/supabase_constants.dart';
import '../models/novel_model.dart';
import '../models/story_model.dart';
import 'auth_service.dart';

class BookmarkService {
  final SupabaseClient _client = Supabase.instance.client;

  String? get _uid => _client.auth.currentUser?.id;

  static const String _savedStorySelect = '''
    story_id,
    stories:story_id (
      *,
      profiles:author_id (full_name, nickname, avatar_url)
    )
  ''';

  static const String _savedNovelSelect = '''
    novel_id,
    novels:novel_id (
      *,
      profiles:author_id (full_name, nickname, avatar_url)
    )
  ''';

  Map<String, dynamic> _mapWithAuthor(Map<String, dynamic> json) {
    final map = Map<String, dynamic>.from(json);
    final p = map['profiles'];
    if (p is Map) {
      map['author_name'] = p['full_name'];
      map['author_nickname'] = p['nickname'];
      map['author_avatar'] = p['avatar_url'];
    }
    return map;
  }

  /// Shared toggle helper – reduces duplication across story/novel/episode.
  Future<bool> _toggle(String field, String id) async {
    final uid = _uid;
    if (uid == null) throw AppException('notLoggedIn');

    final existing = await _client
        .from(SupabaseConstants.bookmarks)
        .select('id')
        .eq('user_id', uid)
        .eq(field, id)
        .maybeSingle();

    if (existing != null) {
      await _client
          .from(SupabaseConstants.bookmarks)
          .delete()
          .eq('user_id', uid)
          .eq(field, id);
      return false;
    }

    await _client
        .from(SupabaseConstants.bookmarks)
        .insert({'user_id': uid, field: id});
    return true;
  }

  Future<bool> isStoryBookmarked(String storyId) async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      final data = await _client
          .from(SupabaseConstants.bookmarks)
          .select('id')
          .eq('user_id', uid)
          .eq('story_id', storyId)
          .maybeSingle();
      return data != null;
    } catch (_) {
      return false;
    }
  }

  Future<bool> toggleStoryBookmark(String storyId) =>
      _toggle('story_id', storyId);

  Future<bool> isNovelBookmarked(String novelId) async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      final data = await _client
          .from(SupabaseConstants.bookmarks)
          .select('id')
          .eq('user_id', uid)
          .eq('novel_id', novelId)
          .maybeSingle();
      return data != null;
    } catch (_) {
      return false;
    }
  }

  Future<bool> toggleNovelBookmark(String novelId) =>
      _toggle('novel_id', novelId);

  Future<bool> toggleEpisodeBookmark(String episodeId) =>
      _toggle('episode_id', episodeId);

  Future<List<StoryModel>> getSavedStories() async {
    final uid = _uid;
    if (uid == null) return [];

    try {
      final data = await _client
          .from(SupabaseConstants.bookmarks)
          .select(_savedStorySelect)
          .eq('user_id', uid)
          .not('story_id', 'is', null)
          .order('created_at', ascending: false);

      final list = <StoryModel>[];
      for (final row in data as List) {
        final s = (row as Map)['stories'];
        if (s is Map) {
          final map = _mapWithAuthor(Map<String, dynamic>.from(s));
          try {
            list.add(StoryModel.fromJson(map));
          } catch (_) {}
        }
      }
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<List<NovelModel>> getSavedNovels() async {
    final uid = _uid;
    if (uid == null) return [];

    try {
      final data = await _client
          .from(SupabaseConstants.bookmarks)
          .select(_savedNovelSelect)
          .eq('user_id', uid)
          .not('novel_id', 'is', null)
          .order('created_at', ascending: false);

      final list = <NovelModel>[];
      for (final row in data as List) {
        final n = (row as Map)['novels'];
        if (n is Map) {
          final map = _mapWithAuthor(Map<String, dynamic>.from(n));
          try {
            list.add(NovelModel.fromJson(map));
          } catch (_) {}
        }
      }
      return list;
    } catch (_) {
      return [];
    }
  }

  /// Uses count query instead of fetching all rows.
  Future<int> getTotalBookmarkCount() async {
    final uid = _uid;
    if (uid == null) return 0;
    try {
      final result = await _client
          .from(SupabaseConstants.bookmarks)
          .count(CountOption.exact)
          .eq('user_id', uid);
      return result;
    } catch (_) {
      return 0;
    }
  }

  Future<int> getStoryBookmarkCount() async {
    final uid = _uid;
    if (uid == null) return 0;
    try {
      final result = await _client
          .from(SupabaseConstants.bookmarks)
          .count(CountOption.exact)
          .eq('user_id', uid)
          .not('story_id', 'is', null);
      return result;
    } catch (_) {
      return 0;
    }
  }

  Future<int> getNovelBookmarkCount() async {
    final uid = _uid;
    if (uid == null) return 0;
    try {
      final result = await _client
          .from(SupabaseConstants.bookmarks)
          .count(CountOption.exact)
          .eq('user_id', uid)
          .not('novel_id', 'is', null);
      return result;
    } catch (_) {
      return 0;
    }
  }
}
