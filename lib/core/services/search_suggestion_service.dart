// lib/core/services/search_suggestion_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SearchSuggestionService {
  static const _freqKey = 'search_freq_v1';
  static const _recentKey = 'search_recent';
  static const _maxFreqEntries = 100;

  Future<void> recordQuery(String raw) async {
    final q = raw.trim().toLowerCase(); // case-normalize
    if (q.length < 2) return;

    final prefs = await SharedPreferences.getInstance();
    final map = _readFreq(prefs);
    map[q] = (map[q] ?? 0) + 1;

    // Prune least-used entries when map grows too large
    if (map.length > _maxFreqEntries) {
      final entries = map.entries.toList()
        ..sort((a, b) => a.value.compareTo(b.value));
      for (var i = 0; i < 20 && i < entries.length; i++) {
        map.remove(entries[i].key);
      }
    }

    await prefs.setString(_freqKey, jsonEncode(map));

    final list = prefs.getStringList(_recentKey) ?? [];
    list.remove(q);
    list.insert(0, q);
    if (list.length > 10) list.removeRange(10, list.length);
    await prefs.setStringList(_recentKey, list);
  }

  Future<List<String>> topQueries({int limit = 10}) async {
    final prefs = await SharedPreferences.getInstance();
    final map = _readFreq(prefs);
    // Prefer queries used at least twice
    final entries = map.entries
        .where((e) => e.value >= 2)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) {
      // fallback to all
      final all = map.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return all.take(limit).map((e) => e.key).toList();
    }
    return entries.take(limit).map((e) => e.key).toList();
  }

  Future<List<String>> recent({int limit = 10}) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_recentKey) ?? [];
    return list.take(limit).toList();
  }

  Future<void> clearRecent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentKey);
  }

  Map<String, int> _readFreq(SharedPreferences prefs) {
    final raw = prefs.getString(_freqKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }
}
