// File: lib/core/utils/network_check.dart
// ─────────────────────────────────────────────────────

import 'dart:async';
import 'dart:io';

/// Quick online/offline check with multiple DNS fallbacks.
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
    for (final host in _hosts) {
      try {
        final result = await InternetAddress.lookup(host).timeout(timeout);
        if (result.isNotEmpty && result.first.rawAddress.isNotEmpty) {
          return true;
        }
      } on SocketException {
        // try next host
      } on TimeoutException {
        // try next host
      } catch (_) {
        // try next host
      }
    }
    return false;
  }
}