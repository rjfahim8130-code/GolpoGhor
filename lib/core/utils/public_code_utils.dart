// lib/core/utils/public_code_utils.dart
import 'dart:math';

/// Short public share codes for stories, novels, episodes, videos, profiles.
class PublicCodeUtils {
  PublicCodeUtils._();

  static const _chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static final _rng = Random.secure();

  /// e.g. GH-A3K9M2 (8 body chars after prefix)
  static String generate({String prefix = 'GH'}) {
    final buf = StringBuffer(prefix);
    buf.write('-');
    for (var i = 0; i < 6; i++) {
      buf.write(_chars[_rng.nextInt(_chars.length)]);
    }
    return buf.toString();
  }
}
