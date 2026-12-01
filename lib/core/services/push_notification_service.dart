import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  StreamSubscription? _sub;
  StreamSubscription? _authSub;
  String? _lastShownId;

  Future<void> init() async {
    try {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const InitializationSettings initializationSettings =
          InitializationSettings(android: initializationSettingsAndroid);

      await _notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (details) {
          debugPrint('Notification tapped: ${details.payload}');
        },
      );

      // Permission (Android 13+)
      final androidImplementation = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidImplementation != null) {
        await androidImplementation.requestNotificationsPermission();
      }

      // Listen to auth changes so we re-subscribe / cancel correctly
      _authSub?.cancel();
      _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
        final event = data.event;
        if (event == AuthChangeEvent.signedOut) {
          _sub?.cancel();
          _sub = null;
          _lastShownId = null;
        } else if (event == AuthChangeEvent.signedIn) {
          _listenToNotifications();
        }
      });

      // Initial subscribe if already logged in
      _listenToNotifications();
    } catch (e) {
      debugPrint('PUSH_INIT_FAILED: $e');
    }
  }

  void _listenToNotifications() {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    // Cancel previous subscription to avoid leaks / wrong user
    _sub?.cancel();

    try {
      _sub = Supabase.instance.client
          .from('notifications')
          .stream(primaryKey: ['id'])
          .eq('user_id', userId)
          .listen((data) {
        if (data.isEmpty) return;

        // Take the newest item (stream order is not guaranteed)
        final latest = data.last;
        final id = latest['id']?.toString();
        if (id == null || id == _lastShownId) return;

        final isRead = latest['is_read'] as bool? ?? false;
        if (isRead) return;

        _lastShownId = id;
        final message = latest['message'] as String? ?? 'নতুন নোটিফিকেশন';
        showNotification(
          id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          title: 'GolpoGhor',
          body: message,
        );
      }, onError: (e) {
        debugPrint('REALTIME_STREAM_ERROR: $e');
      });
    } catch (e) {
      debugPrint('REALTIME_SUBSCRIBE_FAILED: $e');
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      const AndroidNotificationDetails androidNotificationDetails =
          AndroidNotificationDetails(
        'golpoghor_channel',
        'GolpoGhor Notifications',
        channelDescription: 'Notifications for likes, comments, follows, etc.',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'ticker',
      );
      const NotificationDetails notificationDetails =
          NotificationDetails(android: androidNotificationDetails);

      await _notificationsPlugin.show(id, title, body, notificationDetails);
    } catch (e) {
      debugPrint('SHOW_NOTIFICATION_FAILED: $e');
    }
  }

  /// Call on app dispose / logout if needed
  void dispose() {
    _sub?.cancel();
    _authSub?.cancel();
    _sub = null;
    _authSub = null;
  }
}
