// File: lib/core/providers/notification_badge_provider.dart
// ─────────────────────────────────────────────────────
// Unread notification count for inbox icon badge

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/notification_service.dart';

/// Automatically refreshes on auth changes and via realtime stream.
final unreadNotificationCountProvider =
    StateNotifierProvider<UnreadNotificationCountNotifier, int>((ref) {
  return UnreadNotificationCountNotifier();
});

class UnreadNotificationCountNotifier extends StateNotifier<int> {
  UnreadNotificationCountNotifier() : super(0) {
    _init();
  }

  final _service = NotificationService();
  StreamSubscription? _authSub;
  StreamSubscription? _streamSub;

  void _init() {
    _refresh();
    _authSub =
        Supabase.instance.client.auth.onAuthStateChange.listen((event) {
      if (event.event == AuthChangeEvent.signedOut) {
        _stopStream();
        if (mounted) state = 0;
      } else if (event.event == AuthChangeEvent.signedIn) {
        _refresh();
        _startStream();
      }
    });
    _startStream();
  }

  void _startStream() {
    _streamSub?.cancel();
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) return;
    _streamSub = Supabase.instance.client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', uid)
        .listen((_) => _refresh(), onError: (_) {});
  }

  void _stopStream() {
    _streamSub?.cancel();
    _streamSub = null;
  }

  Future<void> _refresh() async {
    try {
      final c = await _service.unreadCount();
      if (mounted) state = c;
    } catch (_) {
      if (mounted) state = 0;
    }
  }

  /// Call after markAllRead / markRead to refresh the badge immediately.
  Future<void> refresh() => _refresh();

  @override
  void dispose() {
    _authSub?.cancel();
    _streamSub?.cancel();
    super.dispose();
  }
}