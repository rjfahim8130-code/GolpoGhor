// File: lib/core/utils/time_ago.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';

class TimeAgo {
  TimeAgo._();

  static String of(BuildContext context, DateTime dt) {
    final l10n = context.l10n;
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final diff = DateTime.now().difference(dt);

    if (diff.inSeconds < 30) return l10n.timeJustNow;

    if (diff.inMinutes < 1) {
      final n = diff.inSeconds;
      return isBn
          ? '$n ${l10n.timeSecondsAgo}'
          : _enPlural(n, 'second', 'seconds');
    }
    if (diff.inMinutes < 60) {
      final n = diff.inMinutes;
      return isBn
          ? '$n ${l10n.timeMinutesAgo}'
          : _enPlural(n, 'minute', 'minutes');
    }
    if (diff.inHours < 24) {
      final n = diff.inHours;
      return isBn ? '$n ${l10n.timeHoursAgo}' : _enPlural(n, 'hour', 'hours');
    }
    if (diff.inDays < 7) {
      final n = diff.inDays;
      return isBn ? '$n ${l10n.timeDaysAgo}' : _enPlural(n, 'day', 'days');
    }
    if (diff.inDays < 30) {
      final n = (diff.inDays / 7).floor();
      return isBn ? '$n ${l10n.timeWeeksAgo}' : _enPlural(n, 'week', 'weeks');
    }
    if (diff.inDays < 365) {
      final n = (diff.inDays / 30).floor();
      return isBn
          ? '$n ${l10n.timeMonthsAgo}'
          : _enPlural(n, 'month', 'months');
    }
    final n = (diff.inDays / 365).floor();
    return isBn ? '$n ${l10n.timeYearsAgo}' : _enPlural(n, 'year', 'years');
  }

  static String _enPlural(int n, String singular, String plural) {
    return n == 1 ? '1 $singular ago' : '$n $plural ago';
  }

  static String compactOf(BuildContext context, int n) =>
      compactNumber(context, n);

  static String compactNumber(BuildContext context, int n) {
    final l10n = context.l10n;
    if (n < 1000) return '$n';
    if (n < 100000) {
      return '${(n / 1000).toStringAsFixed(1)} ${l10n.compactThousand}';
    }
    if (n < 10000000) {
      return '${(n / 100000).toStringAsFixed(1)} ${l10n.compactLakh}';
    }
    return '${(n / 10000000).toStringAsFixed(1)} ${l10n.compactCrore}';
  }

  /// Legacy Bangla-only helper (prefer [of] which is locale-aware).
  static String bn(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 30) return 'এইমাত্র';
    if (diff.inMinutes < 1) return '${diff.inSeconds} সেকেন্ড আগে';
    if (diff.inMinutes < 60) return '${diff.inMinutes} মিনিট আগে';
    if (diff.inHours < 24) return '${diff.inHours} ঘণ্টা আগে';
    if (diff.inDays < 7) return '${diff.inDays} দিন আগে';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()} সপ্তাহ আগে';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()} মাস আগে';
    return '${(diff.inDays / 365).floor()} বছর আগে';
  }
}