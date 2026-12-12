// File: lib/core/services/episode_service.dart
// ─────────────────────────────────────────────────────

import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/supabase_constants.dart';
import '../models/content_block_model.dart';
import '../models/episode_model.dart';
import '../utils/public_code_utils.dart';
import 'auth_service.dart';
import 'r2_storage_service.dart';

class EpisodeService {
  final SupabaseClient _client = Supabase.instance.client;

  String? get _uid => _client.auth.currentUser?.id;

  static const String _selectWithAuthor = '''
    *,
    profiles:author_id (full_name, nickname, avatar_url, follower_count)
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

    // content_blocks থেকে প্রথম image → cover_url (EpisodeCard)
    if (map['cover_url'] == null ||
        (map['cover_url'] is String && (map['cover_url'] as String).isEmpty)) {
      final blocks = map['content_blocks'];
      if (blocks is List) {
        for (final block in blocks) {
          if (block is Map &&
              block['type'] == 'image' &&
              block['image_url'] != null &&
              (block['image_url'] as String).isNotEmpty) {
            map['cover_url'] = block['image_url'];
            break;
          }
        }
      }
    }

    return map;
  }

  Future<List<EpisodeModel>> getFeed({int limit = 20, int offset = 0}) async {
    final data = await _client
        .from(SupabaseConstants.episodes)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);
    return (data as List)
        .map((e) => EpisodeModel.fromJson(
              _mapWithAuthor(Map<String, dynamic>.from(e as Map)),
            ))
        .toList();
  }

  Future<List<EpisodeModel>> getFollowingFeed({
    int limit = 20,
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
        .from(SupabaseConstants.episodes)
        .select(_selectWithAuthor)
        .eq('is_published', true)
        .inFilter('author_id', ids)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);
    return (data as List)
        .map((e) => EpisodeModel.fromJson(
              _mapWithAuthor(Map<String, dynamic>.from(e as Map)),
            ))
        .toList();
  }

  Future<EpisodeModel?> getById(String id) async {
    final data = await _client
        .from(SupabaseConstants.episodes)
        .select(_selectWithAuthor)
        .eq('id', id)
        .maybeSingle();
    if (data == null) return null;
    return EpisodeModel.fromJson(
      _mapWithAuthor(Map<String, dynamic>.from(data)),
    );
  }

  Future<List<EpisodeModel>> getByNovel(
    String novelId, {
    bool includeDrafts = false,
  }) async {
    var q = _client
        .from(SupabaseConstants.episodes)
        .select(_selectWithAuthor)
        .eq('novel_id', novelId);
    if (!includeDrafts) {
      q = q.eq('is_published', true);
    }
    final data = await q.order('chapter_number', ascending: true);
    return (data as List)
        .map((e) => EpisodeModel.fromJson(
              _mapWithAuthor(Map<String, dynamic>.from(e as Map)),
            ))
        .toList();
  }

  Future<EpisodeModel> addEpisode({
    required String novelId,
    required String title,
    required List<ContentBlockModel> contentBlocks,
    int? chapterNumber,
  }) async {
    final uid = _uid;
    if (uid == null) throw AppException('notLoggedIn');

    final novel = await _client
        .from(SupabaseConstants.novels)
        .select('author_id')
        .eq('id', novelId)
        .maybeSingle();
    if (novel == null || novel['author_id'] != uid) {
      throw AppException('noEpisodePermission');
    }

    int number = chapterNumber ?? 1;
    if (chapterNumber == null) {
      final existing = await _client
          .from(SupabaseConstants.episodes)
          .select('chapter_number')
          .eq('novel_id', novelId)
          .order('chapter_number', ascending: false)
          .limit(1);
      if ((existing as List).isNotEmpty) {
        number = ((existing.first as Map)['chapter_number'] as num).toInt() + 1;
      }
    }

    final blocksJson = contentBlocks.map((e) => e.toJson()).toList();
    final sizeInBytes = utf8.encode(jsonEncode(blocksJson)).length;
    if (sizeInBytes > 500 * 1024) {
      throw AppException('contentTooLarge');
    }

    final data = await _client
        .from(SupabaseConstants.episodes)
        .insert({
          'novel_id': novelId,
          'author_id': uid,
          'chapter_number': number,
          'title': title.trim(),
          'content_blocks': blocksJson,
          'is_published': true,
          'public_code': PublicCodeUtils.generate(),
        })
        .select()
        .single();

    return EpisodeModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<EpisodeModel> updateEpisode({
    required String episodeId,
    String? title,
    List<ContentBlockModel>? contentBlocks,
  }) async {
    final uid = _uid;
    if (uid == null) throw AppException('notLoggedIn');

    final map = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (title != null) map['title'] = title.trim();
    if (contentBlocks != null) {
      final json = contentBlocks.map((e) => e.toJson()).toList();
      final bytes = utf8.encode(jsonEncode(json)).length;
      if (bytes > 500 * 1024) throw AppException('contentTooLarge');
      map['content_blocks'] = json;
    }

    final data = await _client
        .from(SupabaseConstants.episodes)
        .update(map)
        .eq('id', episodeId)
        .eq('author_id', uid)
        .select()
        .single();
    return EpisodeModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> deleteEpisode(String episodeId) async {
    final uid = _uid;
    if (uid == null) throw AppException('notLoggedIn');

    try {
      final row = await _client
          .from(SupabaseConstants.episodes)
          .select('content_blocks')
          .eq('id', episodeId)
          .eq('author_id', uid)
          .maybeSingle();
      if (row != null) {
        final storage = R2StorageService();
        final blocks = row['content_blocks'] as List? ?? [];
        for (final b in blocks) {
          if (b is Map && b['image_url'] != null) {
            await storage.deleteByUrl(b['image_url'].toString());
          }
        }
      }
    } catch (_) {}

    await _client
        .from(SupabaseConstants.episodes)
        .delete()
        .eq('id', episodeId)
        .eq('author_id', uid);
  }

  Future<int> recordView(String episodeId) async {
    try {
      final result = await _client.rpc(
        SupabaseConstants.rpcRecordView,
        params: {'p_type': 'episode', 'p_id': episodeId},
      );
      if (result is int) return result;
      if (result is num) return result.toInt();
      return 0;
    } catch (_) {
      return 0;
    }
  }
}