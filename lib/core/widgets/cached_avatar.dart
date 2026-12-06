// File: lib/core/widgets/cached_avatar.dart
// ─────────────────────────────────────────────────────

import 'package:cached_network_image/cached_network_image.dart';
import 'package:characters/characters.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routing/route_names.dart';
import '../theme/app_colors.dart';

class CachedAvatar extends StatelessWidget {
  final String? userId;
  final String? imageUrl;
  final String name;
  final double radius;
  final bool tappable;
  final Color? backgroundColor;
  final Color? textColor;

  const CachedAvatar({
    super.key,
    this.userId,
    this.imageUrl,
    required this.name,
    this.radius = 20,
    this.tappable = true,
    this.backgroundColor,
    this.textColor,
  });

  void _openProfile(BuildContext context) {
    if (!tappable) return;
    if (userId == null || userId!.isEmpty) return;
    context.push('${RouteNames.user}/$userId');
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;
    final trimmed = name.trim();
    final initial = trimmed.isNotEmpty ? trimmed.characters.first : '?';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = backgroundColor ??
        (isDark
            ? AppColors.primary.withValues(alpha: 0.22)
            : AppColors.primary.withValues(alpha: 0.15));
    final fg = textColor ?? AppColors.primary;

    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      backgroundImage: hasImage ? CachedNetworkImageProvider(imageUrl!) : null,
      child: hasImage
          ? null
          : Text(
              initial,
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.bold,
                fontSize: radius * 0.85,
              ),
            ),
    );

    if (!tappable || userId == null || userId!.isEmpty) return avatar;

    return GestureDetector(
      onTap: () => _openProfile(context),
      behavior: HitTestBehavior.opaque,
      child: avatar,
    );
  }
}