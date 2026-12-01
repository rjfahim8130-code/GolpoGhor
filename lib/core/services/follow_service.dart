// lib/core/services/follow_service.dart
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/supabase_constants.dart';
import '../models/user_model.dart';
import 'notification_service.dart';

class AppException implements Exception {
  final String message;
  AppException(this.message);
  @override
  String toString() => message;
}

class FollowService {
  final SupabaseClient _client = Supabase.instance.client;
  final _notif = NotificationService();

  String? get _uid => _client.auth.currentUser?.id;

  Future<bool> isFollowing(String targetUserId) async {
    final uid = _uid;
    if (uid == null || uid == targetUserId) return false;
    final data = await _client
        .from(SupabaseConstants.follows)
        .select('follower_id')
        .eq('follower_id', uid)
        .eq('following_id', targetUserId)
        .maybeSingle();
    return data != null;
  }

  /// Toggle follow/unfollow.
  /// Follower/following counts are updated by the DB trigger
  /// (see supabase/sql/04_rls_and_triggers.sql).
  Future<bool> toggleFollow(String targetUserId) async {
    final uid = _uid;
    if (uid == null) throw AppException('notLoggedIn');
    if (uid == targetUserId) throw AppException('cannotFollowSelf');

    try {
      final existing = await _client
          .from(SupabaseConstants.follows)
          .select('follower_id')
          .eq('follower_id', uid)
          .eq('following_id', targetUserId)
          .maybeSingle();

      if (existing != null) {
        await _client
            .from(SupabaseConstants.follows)
            .delete()
            .eq('follower_id', uid)
            .eq('following_id', targetUserId);
        return false;
      }

      await _client.from(SupabaseConstants.follows).insert({
        'follower_id': uid,
        'following_id': targetUserId,
      });

      // Fire-and-forget notification
      try {
        await _notif.create(
          targetUserId: targetUserId,
          actorId: uid,
          type: 'follow',
          targetType: 'profile',
          targetId: uid,
        );
      } catch (e) {
        debugPrint('FOLLOW_NOTIF_FAILED: $e');
      }

      return true;
    } catch (e) {
      debugPrint('TOGGLE_FOLLOW_FAILED: $e');
      throw AppException('followFailed');
    }
  }

  Future<List<UserModel>> getFollowers(String userId) async {
    final data = await _client
        .from(SupabaseConstants.follows)
        .select('''
          follower_id,
          profiles:follower_id (*)
        ''')
        .eq('following_id', userId)
        .order('created_at', ascending: false);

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

  Future<List<UserModel>> getFollowing(String userId) async {
    final data = await _client
        .from(SupabaseConstants.follows)
        .select('''
          following_id,
          profiles:following_id (*)
        ''')
        .eq('follower_id', userId)
        .order('created_at', ascending: false);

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
}
