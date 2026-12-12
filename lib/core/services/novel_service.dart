// File: lib/core/services/novel_service.dart
// ─────────────────────────────────────────────────────

import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_constants.dart';
import '../constants/supabase_constants.dart';
import '../models/episode_model.dart';
import '../models/novel_model.dart';
import '../utils/public_code_utils.dart';
import 'auth_service.dart';
import 'r2_storage_service.dart';

class NovelService {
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

  List<NovelModel> _mapList(dynamic data) {
    return (data as List)
        .map((e) => NovelModel.fromJson(
              _mapWithAuthor(Map<String, dynamic>.from(e as Map)),
            ))
        .toList();
  }

  Future<List<NovelModel>> getFeed({
    int limit = AppConstants.feedPageSize,
    int offset = 0,
  }) async {
    final data = await _client
        .from(SupabaseConstants.novels)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .eq('is_draft', false)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);
    return _mapList(data);
  }

  Future<List<NovelModel>> getTrending({int limit = 40}) async {
    final data = await _client
        .from(SupabaseConstants.novels)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .eq('is_draft', false)
        .order('view_count', ascending: false)
        .limit(limit);
    return _mapList(data);
  }

  Future<List<NovelModel>> getPopular({int limit = 40}) async {
    final data = await _client
        .from(SupabaseConstants.novels)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .eq('is_draft', false)
        .order('reaction_count', ascending: false)
        .limit(limit);
    return _mapList(data);
  }

  Future<List<NovelModel>> getFollowingFeed({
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
        .from(SupabaseConstants.novels)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .eq('is_draft', false)
        .inFilter('author_id', ids)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);
    return _mapList(data);
  }

  Future<List<NovelModel>> getByCategory(
    String category, {
    int limit = 30,
  }) async {
    final data = await _client
        .from(SupabaseConstants.novels)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .eq('is_draft', false)
        .eq('category', category)
        .order('created_at', ascending: false)
        .limit(limit);
    return _mapList(data);
  }

  Future<List<NovelModel>> getByCategories(
    List<String> categories, {
    int limit = 40,
  }) async {
    if (categories.isEmpty) return [];
    final data = await _client
        .from(SupabaseConstants.novels)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .eq('is_draft', false)
        .inFilter('category', categories)
        .order('created_at', ascending: false)
        .limit(limit);
    return _mapList(data);
  }

  Future<List<NovelModel>> getByAuthor(
    String authorId, {
    int limit = 50,
  }) async {
    final data = await _client
        .from(SupabaseConstants.novels)
        .select(_selectWithAuthor)
        .eq('author_id', authorId)
        .eq('is_published', true)
        .eq('is_draft', false)
        .order('created_at', ascending: false)
        .limit(limit);
    return _mapList(data);
  }

  Future<NovelModel?> getById(String id) async {
    final data = await _client
        .from(SupabaseConstants.novels)
        .select(_selectWithAuthor)
        .eq('id', id)
        .maybeSingle();
    if (data == null) return null;
    return NovelModel.fromJson(_mapWithAuthor(Map<String, dynamic>.from(data)));
  }

  Future<List<NovelModel>> getMyNovels({bool draftsOnly = false}) async {
    final uid = _uid;
    if (uid == null) return [];

    var query =
        _client.from(SupabaseConstants.novels).select().eq('author_id', uid);
    if (draftsOnly) {
      query = query.eq('is_draft', true);
    }
    final data = await query.order('updated_at', ascending: false);
    return (data as List)
        .map((e) => NovelModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<EpisodeModel>> getEpisodes(String novelId) async {
    final data = await _client
        .from(SupabaseConstants.episodes)
        .select()
        .eq('novel_id', novelId)
        .order('chapter_number', ascending: true);
    return (data as List)
        .map((e) => EpisodeModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<NovelModel> createNovel({
    required String title,
    String? description,
    String? category,
    List<String>? tags,
    String? coverUrl,
    bool isDraft = false,
  }) async {
    final uid = _uid;
    if (uid == null) throw AppException('notLoggedIn');

    final data = await _client
        .from(SupabaseConstants.novels)
        .insert({
          'author_id': uid,
          'title': title.trim(),
          'description': description?.trim() ?? '',
          'category': category,
          'tags': tags ?? [],
          'cover_url': coverUrl,
          'is_published': !isDraft,
          'is_draft': isDraft,
          'public_code': PublicCodeUtils.generate(),
        })
        .select()
        .single();

    return NovelModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<NovelModel> updateNovel({
    required String novelId,
    String? title,
    String? description,
    String? category,
    List<String>? tags,
    String? coverUrl,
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
    if (isDraft != null) {
      map['is_draft'] = isDraft;
      map['is_published'] = !isDraft;
    }
    if (isPublished != null) map['is_published'] = isPublished;

    final data = await _client
        .from(SupabaseConstants.novels)
        .update(map)
        .eq('id', novelId)
        .eq('author_id', uid)
        .select()
        .single();

    return NovelModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> deleteNovel(String novelId) async {
    final uid = _uid;
    if (uid == null) throw AppException('notLoggedIn');

    try {
      final storage = R2StorageService();

      final eps = await _client
          .from(SupabaseConstants.episodes)
          .select('content_blocks')
          .eq('novel_id', novelId)
          .eq('author_id', uid);

      for (final ep in (eps as List)) {
        final blocks = (ep as Map)['content_blocks'] as List? ?? [];
        for (final b in blocks) {
          if (b is Map && b['image_url'] != null) {
            await storage.deleteByUrl(b['image_url'].toString());
          }
        }
      }

      final novel = await _client
          .from(SupabaseConstants.novels)
          .select('cover_url')
          .eq('id', novelId)
          .eq('author_id', uid)
          .maybeSingle();
      await storage.deleteByUrl(novel?['cover_url'] as String?);
    } catch (_) {}

    await _client
        .from(SupabaseConstants.episodes)
        .delete()
        .eq('novel_id', novelId)
        .eq('author_id', uid);
    await _client
        .from(SupabaseConstants.novels)
        .delete()
        .eq('id', novelId)
        .eq('author_id', uid);
  }

  Future<int> recordView(String novelId) async {
    try {
      final result = await _client.rpc(
        SupabaseConstants.rpcRecordView,
        params: {'p_type': 'novel', 'p_id': novelId},
      );
      if (result is int) return result;
      if (result is num) return result.toInt();
      return 0;
    } catch (_) {
      return 0;
    }
  }
}