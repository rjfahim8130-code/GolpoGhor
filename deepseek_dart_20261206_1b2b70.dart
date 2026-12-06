// File: lib/core/utils/public_code_utils.dart
// ─────────────────────────────────────────────────────

import 'dart:math';

class PublicCodeUtils {
  PublicCodeUtils._();

  /// Avoid confusing characters: 0/O, 1/I, L
  static const String _chars = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  static final Random _rng = Random.secure();

  static const String defaultPrefix = 'GH';
  static const int bodyLength = 6;

  /// Generate a fresh code with optional prefix.
  /// e.g. GH-A3K9M2
  static String generate({String prefix = defaultPrefix}) {
    final buf = StringBuffer(prefix);
    buf.write('-');
    for (var i = 0; i < bodyLength; i++) {
      buf.write(_chars[_rng.nextInt(_chars.length)]);
    }
    return buf.toString();
  }

  /// Normalize user input before lookup (trim + uppercase).
  static String normalize(String? raw) {
    if (raw == null) return '';
    return raw.trim().toUpperCase();
  }

  /// Basic shape validation: XX-YYYYYY (prefix 2-4 chars, body 6).
  static bool isValid(String? raw) {
    if (raw == null) return false;
    final t = raw.trim().toUpperCase();
    return RegExp(r'^[A-Z]{2,4}-[A-Z0-9]{6}$').hasMatch(t);
  }

  /// For invite/profile codes without prefix — returns 8 chars.
  static String generateInvite() {
    final buf = StringBuffer();
    for (var i = 0; i < 8; i++) {
      buf.write(_chars[_rng.nextInt(_chars.length)]);
    }
    return buf.toString();
  }
}