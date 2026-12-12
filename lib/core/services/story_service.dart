// File: lib/core/services/story_service.dart
// ─────────────────────────────────────────────────────

import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_constants.dart';
import '../constants/supabase_constants.dart';
import '../models/content_block_model.dart';
import '../models/story_model.dart';
import '../utils/public_code_utils.dart';
import 'auth_service.dart';
import 'r2_storage_service.dart';

class StoryService {
  final SupabaseClient _client = Supabase.instance.client;

  String? get _uid => _client.auth.currentUser?.id;

  static const String _selectWithAuthor = '''
    *,
    profiles:author_id (
      full_name,
      nickname,
      avatar_url,
      follower_count
    )
  ''';

  Map<String, dynamic> _mapWithAuthor(Map<String, dynamic> json) {
    final map = Map<String, dynamic>.from(json);
    final profiles = map['profiles'];
    if (profiles is Map) {
      map['author_name'] = profiles['full_name'];
      map['author_nickname'] = profiles['nickname'];
      map['author_avatar'] = profiles['avatar_url'];
      map['author_follower_count'] = profiles['follower_count'] ?? 0;
    }
    return map;
  }

  List<StoryModel> _mapList(dynamic data) {
    return (data as List)
        .map((e) => StoryModel.fromJson(
              _mapWithAuthor(Map<String, dynamic>.from(e as Map)),
            ))
        .toList();
  }

  Future<List<StoryModel>> getFeed({
    int limit = AppConstants.feedPageSize,
    int offset = 0,
  }) async {
    final data = await _client
        .from(SupabaseConstants.stories)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .eq('is_draft', false)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);
    return _mapList(data);
  }

  Future<List<StoryModel>> getTrending({int limit = 40}) async {
    final data = await _client
        .from(SupabaseConstants.stories)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .eq('is_draft', false)
        .order('view_count', ascending: false)
        .limit(limit);
    return _mapList(data);
  }

  Future<List<StoryModel>> getPopular({int limit = 40}) async {
    final data = await _client
        .from(SupabaseConstants.stories)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .eq('is_draft', false)
        .order('reaction_count', ascending: false)
        .limit(limit);
    return _mapList(data);
  }

  /// Stories from authors the current user follows.
  Future<List<StoryModel>> getFollowingFeed({
    int limit = 40,
    int offset = 0,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return [];
    final rows = await _client
        .from(SupabaseConstants.follows)
        .select('following_id')
        .eq('follower_id', uid);
    final ids = (rows as List)
        .map((e) => (e as Map)['following_id'] as String?)
        .whereType<String>()
        .toList();
    if (ids.isEmpty) return [];
    final data = await _client
        .from(SupabaseConstants.stories)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .eq('is_draft', false)
        .inFilter('author_id', ids)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);
    return _mapList(data);
  }

  Future<List<StoryModel>> getByCategory(
    String category, {
    int limit = 30,
  }) async {
    final data = await _client
        .from(SupabaseConstants.stories)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .eq('is_draft', false)
        .eq('category', category)
        .order('created_at', ascending: false)
        .limit(limit);
    return _mapList(data);
  }

  Future<List<StoryModel>> getByCategories(
    List<String> categories, {
    int limit = 40,
  }) async {
    if (categories.isEmpty) return [];
    final data = await _client
        .from(SupabaseConstants.stories)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .eq('is_draft', false)
        .inFilter('category', categories)
        .order('created_at', ascending: false)
        .limit(limit);
    return _mapList(data);
  }

  Future<List<StoryModel>> getByAuthor(
    String authorId, {
    int limit = 50,
  }) async {
    final data = await _client
        .from(SupabaseConstants.stories)
        .select(_selectWithAuthor)
        .eq('author_id', authorId)
        .eq('is_published', true)
        .eq('is_draft', false)
        .order('created_at', ascending: false)
        .limit(limit);
    return _mapList(data);
  }

  Future<StoryModel?> getById(String id) async {
    final data = await _client
        .from(SupabaseConstants.stories)
        .select(_selectWithAuthor)
        .eq('id', id)
        .maybeSingle();
    if (data == null) return null;
    return StoryModel.fromJson(
      _mapWithAuthor(Map<String, dynamic>.from(data)),
    );
  }

  Future<List<StoryModel>> getMyStories({bool draftsOnly = false}) async {
    final uid = _uid;
    if (uid == null) return [];

    var query =
        _client.from(SupabaseConstants.stories).select().eq('author_id', uid);
    if (draftsOnly) {
      query = query.eq('is_draft', true);
    }
    final data = await query.order('updated_at', ascending: false);
    return (data as List)
        .map((e) => StoryModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<StoryModel> createStory({
    required String title,
    String? description,
    String? category,
    List<String>? tags,
    String? coverUrl,
    required List<ContentBlockModel> contentBlocks,
    bool isDraft = false,
  }) async {
    final uid = _uid;
    if (uid == null) throw AppException('notLoggedIn');

    final blocksJson = contentBlocks.map((e) => e.toJson()).toList();
    final sizeInBytes = utf8.encode(jsonEncode(blocksJson)).length;
    if (sizeInBytes > 500 * 1024) {
      throw AppException('contentTooLarge');
    }

    final data = await _client
        .from(SupabaseConstants.stories)
        .insert({
          'author_id': uid,
          'title': title.trim(),
          'description': description?.trim() ?? '',
          'category': category,
          'tags': tags ?? [],
          'cover_url': coverUrl,
          'content_blocks': blocksJson,
          'is_published': !isDraft,
          'is_draft': isDraft,
          'public_code': PublicCodeUtils.generate(),
        })
        .select()
        .single();

    return StoryModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<StoryModel> updateStory({
    required String storyId,
    String? title,
    String? description,
    String? category,
    List<String>? tags,
    String? coverUrl,
    List<ContentBlockModel>? contentBlocks,
    bool? isDraft,
    bool? isPublished,
  }) async {
    final uid = _uid;
    if (uid == null) throw AppException('notLoggedIn');

    final map = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (title != null) map['title'] = title.trim();
    if (description != null) map['description'] = description.trim();
    if (category != null) map['category'] = category;
    if (tags != null) map['tags'] = tags;
    if (coverUrl != null) map['cover_url'] = coverUrl;
    if (contentBlocks != null) {
      final blocksJson = contentBlocks.map((e) => e.toJson()).toList();
      final sizeInBytes = utf8.encode(jsonEncode(blocksJson)).length;
      if (sizeInBytes > 500 * 1024) {
        throw AppException('contentTooLarge');
      }
      map['content_blocks'] = blocksJson;
    }
    if (isDraft != null) {
      map['is_draft'] = isDraft;
      map['is_published'] = !isDraft;
    }
    if (isPublished != null) map['is_published'] = isPublished;

    final data = await _client
        .from(SupabaseConstants.stories)
        .update(map)
        .eq('id', storyId)
        .eq('author_id', uid)
        .select()
        .single();

    return StoryModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> deleteStory(String storyId) async {
    final uid = _uid;
    if (uid == null) throw AppException('notLoggedIn');

    try {
      final row = await _client
          .from(SupabaseConstants.stories)
          .select('cover_url, content_blocks')
          .eq('id', storyId)
          .eq('author_id', uid)
          .maybeSingle();

      if (row != null) {
        final storage = R2StorageService();
        await storage.deleteByUrl(row['cover_url'] as String?);

        final blocks = row['content_blocks'] as List? ?? [];
        for (final b in blocks) {
          if (b is Map && b['image_url'] != null) {
            await storage.deleteByUrl(b['image_url'].toString());
          }
        }
      }
    } catch (_) {}

    await _client
        .from(SupabaseConstants.stories)
        .delete()
        .eq('id', storyId)
        .eq('author_id', uid);
  }

  Future<int> recordView(String storyId) async {
    try {
      final result = await _client.rpc(
        SupabaseConstants.rpcRecordView,
        params: {'p_type': 'story', 'p_id': storyId},
      );
      if (result is int) return result;
      if (result is num) return result.toInt();
      return 0;
    } catch (_) {
      return 0;
    }
  }
}