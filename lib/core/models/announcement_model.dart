// File: lib/core/models/announcement_model.dart
// ─────────────────────────────────────────────────────

class AnnouncementModel {
  final String id;
  final String imageUrl;
  final DateTime createdAt;

  const AnnouncementModel({
    required this.id,
    required this.imageUrl,
    required this.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
