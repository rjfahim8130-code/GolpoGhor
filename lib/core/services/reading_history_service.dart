// File: lib/core/services/reading_history_service.dart
// ─────────────────────────────────────────────────────

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ReadingHistoryItem {
  final String id;
  final String title;
  final String? author;
  final String? coverUrl;
  final String kind;
  /// 0.0 – 1.0 reading position
  final double progress;
  final DateTime lastReadAt;

  ReadingHistoryItem({
    required this.id,
    required this.title,
    this.author,
    this.coverUrl,
    required this.kind,
    this.progress = 0,
    required this.lastReadAt,
  });

  int get progressPercent => (progress.clamp(0.0, 1.0) * 100).round();

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'cover_url': coverUrl,
        'kind': kind,
        'progress': progress.clamp(0.0, 1.0),
        'last_read_at': lastReadAt.toIso8601String(),
      };

  factory ReadingHistoryItem.fromJson(Map<String, dynamic> json) {
    final p = (json['progress'] as num?)?.toDouble() ?? 0;
    return ReadingHistoryItem(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      author: json['author'] as String?,
      coverUrl: json['cover_url'] as String?,
      kind: json['kind'] as String? ?? 'story',
      progress: p.isNaN ? 0 : p.clamp(0.0, 1.0),
      lastReadAt: DateTime.tryParse(json['last_read_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class ReadingHistoryService {
  static const _key = 'reading_history_v1';
  static const int _maxItems = 50;

  Future<List<ReadingHistoryItem>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) =>
              ReadingHistoryItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList()
        ..sort((a, b) => b.lastReadAt.compareTo(a.lastReadAt));
    } catch (_) {
      return [];
    }
  }

  Future<ReadingHistoryItem?> getById(String id) async {
    final items = await getAll();
    try {
      return items.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> record({
    required String id,
    required String title,
    String? author,
    String? coverUrl,
    required String kind,
    double progress = 0,
  }) async {
    final p = progress.isNaN ? 0.0 : progress.clamp(0.0, 1.0);
    final items = await getAll();
    // Keep higher progress if re-opening briefly at 0 before restore
    double keep = p;
    final existingIdx = items.indexWhere((e) => e.id == id);
    if (existingIdx >= 0 && p < 0.01) {
      keep = items[existingIdx].progress;
    }
    items.removeWhere((e) => e.id == id);
    items.insert(
      0,
      ReadingHistoryItem(
        id: id,
        title: title,
        author: author,
        coverUrl: coverUrl,
        kind: kind,
        progress: keep,
        lastReadAt: DateTime.now(),
      ),
    );
    if (items.length > _maxItems) {
      items.removeRange(_maxItems, items.length);
    }
    await _save(items);
  }

  Future<void> updateProgress(String id, double progress) async {
    final p = progress.isNaN ? 0.0 : progress.clamp(0.0, 1.0);
    final items = await getAll();
    final idx = items.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    final item = items[idx];
    items[idx] = ReadingHistoryItem(
      id: item.id,
      title: item.title,
      author: item.author,
      coverUrl: item.coverUrl,
      kind: item.kind,
      progress: p,
      lastReadAt: DateTime.now(),
    );
    // Move to front (most recent)
    final updated = items.removeAt(idx);
    items.insert(0, updated);
    await _save(items);
  }

  Future<void> remove(String id) async {
    final items = await getAll();
    items.removeWhere((e) => e.id == id);
    await _save(items);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  Future<void> _save(List<ReadingHistoryItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }
}
