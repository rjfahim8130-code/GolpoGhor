// File: lib/core/services/block_service.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/supabase_constants.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

class BlockService {
  final SupabaseClient _client = Supabase.instance.client;

  String? get _uid => _client.auth.currentUser?.id;

  Future<bool> isBlocked(String targetUserId) async {
    final uid = _uid;
    if (uid == null || uid == targetUserId) return false;
    try {
      final row = await _client
          .from(SupabaseConstants.blocks)
          .select('blocker_id')
          .eq('blocker_id', uid)
          .eq('blocked_id', targetUserId)
          .maybeSingle();
      return row != null;
    } catch (e) {
      debugPrint('IS_BLOCKED_FAILED: $e');
      return false;
    }
  }

  Future<bool> toggleBlock(String targetUserId) async {
    final uid = _uid;
    if (uid == null) throw AppException('notLoggedIn');
    if (uid == targetUserId) throw AppException('cannotBlockSelf');

    final existing = await _client
        .from(SupabaseConstants.blocks)
        .select('blocker_id')
        .eq('blocker_id', uid)
        .eq('blocked_id', targetUserId)
        .maybeSingle();

    if (existing != null) {
      await _client
          .from(SupabaseConstants.blocks)
          .delete()
          .eq('blocker_id', uid)
          .eq('blocked_id', targetUserId);
      return false;
    }

    await _client.from(SupabaseConstants.blocks).insert({
      'blocker_id': uid,
      'blocked_id': targetUserId,
    });

    try {
      await _client
          .from(SupabaseConstants.follows)
          .delete()
          .eq('follower_id', uid)
          .eq('following_id', targetUserId);
      await _client
          .from(SupabaseConstants.follows)
          .delete()
          .eq('follower_id', targetUserId)
          .eq('following_id', uid);
    } catch (e) {
      debugPrint('BLOCK_UNFOLLOW_FAILED: $e');
    }

    return true;
  }

  Future<List<UserModel>> listBlocked({int limit = 100}) async {
    final uid = _uid;
    if (uid == null) return [];

    final data = await _client
        .from(SupabaseConstants.blocks)
        .select('''
          blocked_id,
          profiles:blocked_id (*)
        ''')
        .eq('blocker_id', uid)
        .order('created_at', ascending: false)
        .limit(limit);

    final list = <UserModel>[];
    for (final row in data as List) {
      final p = (row as Map)['profiles'];
      if (p is Map) {
        try {
          list.add(UserModel.fromJson(Map<String, dynamic>.from(p)));
        } catch (_) {}
      }
    }
    return list;
  }

  Future<int> countBlocked() async {
    final uid = _uid;
    if (uid == null) return 0;
    try {
      return await _client
          .from(SupabaseConstants.blocks)
          .count(CountOption.exact)
          .eq('blocker_id', uid);
    } catch (_) {
      return 0;
    }
  }

  Future<Set<String>> blockedIds() async {
    final uid = _uid;
    if (uid == null) return {};
    try {
      final data = await _client
          .from(SupabaseConstants.blocks)
          .select('blocked_id')
          .eq('blocker_id', uid);
      return (data as List)
          .map((e) => (e as Map)['blocked_id'] as String?)
          .whereType<String>()
          .toSet();
    } catch (_) {
      return {};
    }
  }
}