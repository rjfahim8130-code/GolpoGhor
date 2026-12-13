// File: lib/core/services/announcement_service.dart
// ─────────────────────────────────────────────────────

import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/announcement_model.dart';
import 'r2_storage_service.dart';

class AnnouncementService {
  final _client = Supabase.instance.client;
  final _storage = R2StorageService();

  Future<List<AnnouncementModel>> getAnnouncements() async {
    try {
      final data = await _client
          .from('announcements')
          .select()
          .order('created_at', ascending: false);
      return (data as List)
          .map((e) => AnnouncementModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> addAnnouncement(File image) async {
    final url = await _storage.uploadImage(
      file: image,
      folder: 'announcements',
    );
    await _client.from('announcements').insert({'image_url': url});
  }

  Future<void> deleteAnnouncement(String id, String imageUrl) async {
    await _client.from('announcements').delete().eq('id', id);
    try {
      await _storage.deleteByUrl(imageUrl);
    } catch (_) {}
  }
}
