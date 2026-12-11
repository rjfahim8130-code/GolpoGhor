// File: lib/core/services/follow_service.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/supabase_constants.dart';
import '../models/user_model.dart';
import 'auth_service.dart';
import 'notification_service.dart';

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
    try {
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
          } catch (e) {
            debugPrint('FOLLOWER_MAP_FAILED: $e');
          }
        }
      }
      return list;
    } catch (e) {
      debugPrint('FOLLOWERS_LOAD_FAILED: $e');
      return [];
    }
  }

  Future<List<UserModel>> getFollowing(String userId) async {
    try {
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
          } catch (e) {
            debugPrint('FOLLOWING_MAP_FAILED: $e');
          }
        }
      }
      return list;
    } catch (e) {
      debugPrint('FOLLOWING_LOAD_FAILED: $e');
      return [];
    }
  }
}