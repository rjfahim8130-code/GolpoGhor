// File: lib/core/models/dynamic_link_model.dart
// ─────────────────────────────────────────────────────

class DynamicLinkModel {
  final String id;
  final String label;
  final String url;
  final String icon;
  final bool isActive;

  const DynamicLinkModel({
    required this.id,
    required this.label,
    required this.url,
    this.icon = 'link',
    this.isActive = true,
  });

  factory DynamicLinkModel.fromJson(Map<String, dynamic> json) {
    return DynamicLinkModel(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      url: json['url'] as String? ?? '',
      icon: json['icon'] as String? ?? 'link',
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'url': url,
      'icon': icon,
      'is_active': isActive,
    };
  }
}
