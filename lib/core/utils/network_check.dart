// File: lib/core/utils/network_check.dart
// ─────────────────────────────────────────────────────

import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import 'network_check_io.dart' if (dart.library.html) 'network_check_stub.dart'
    as net;

/// Online/offline check.
///
/// On **web**, `dart:io` DNS does not work → previously always reported offline
/// and Splash sent users to the Offline screen. Web uses HTTP probes and
/// defaults to **online** if probes fail (avoids blocking the app on first load).
class NetworkCheck {
  NetworkCheck._();

  static const _hosts = [
    'dns.google',
    'one.one.one.one',
    'cloudflare.com',
  ];

  static Future<bool> isOnline({
    Duration timeout = const Duration(milliseconds: 2500),
  }) async {
    if (kIsWeb) {
      return _isOnlineWeb(timeout: timeout);
    }
    return _isOnlineNative(timeout: timeout);
  }

  static Future<bool> _isOnlineWeb({required Duration timeout}) async {
    try {
      final res = await http
          .head(Uri.parse('https://www.gstatic.com/generate_204'))
          .timeout(timeout);
      if (res.statusCode >= 200 && res.statusCode < 500) return true;
    } catch (_) {}
    try {
      final res = await http
          .get(
            Uri.parse('https://dns.google/resolve?name=example.com&type=A'),
          )
          .timeout(timeout);
      if (res.statusCode >= 200 && res.statusCode < 500) return true;
    } catch (_) {}
    // Unknown on web → treat as online so Splash does not force /offline
    return true;
  }

  static Future<bool> _isOnlineNative({required Duration timeout}) async {
    for (final host in _hosts) {
      try {
        final result = await net.InternetAddress.lookup(host).timeout(timeout);
        if (result.isNotEmpty && result.first.rawAddress.isNotEmpty) {
          return true;
        }
      } on TimeoutException {
        // next host
      } catch (_) {
        // next host
      }
    }
    // Fallback HTTP probe (some networks block DNS quirks)
    try {
      final res = await http
          .head(Uri.parse('https://www.gstatic.com/generate_204'))
          .timeout(timeout);
      return res.statusCode >= 200 && res.statusCode < 500;
    } catch (_) {
      return false;
    }
  }
}
