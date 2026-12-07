// File: lib/features/reader/presentation/widgets/reader_watermark.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';

/// Reader watermark that adapts to reader theme (light / sepia / dark).
/// Pass [tint] from the parent based on current ReaderTheme so it stays
/// visible on every background while remaining subtle.
class ReaderWatermark extends StatelessWidget {
  static const Color brandGreen = Color(0xFF159447);

  /// Tint color for logo + diagonal lines. Parent should set this from
  /// the active reader theme (not app Theme.brightness).
  final Color tint;

  /// Logo opacity (0–1). Default tuned for readability without distraction.
  final double logoOpacity;

  /// Diagonal lines opacity.
  final double linesOpacity;

  const ReaderWatermark({
    super.key,
    this.tint = brandGreen,
    this.logoOpacity = 0.10,
    this.linesOpacity = 0.06,
  });

  /// Convenience: build tint + opacities for the three reader themes.
  factory ReaderWatermark.forTheme({
    required bool isLight,
    required bool isSepia,
    required bool isDark,
  }) {
    if (isDark) {
      // Near-black bg (#18191A) → soft light gray / green-tinted light
      return const ReaderWatermark(
        tint: Color(0xFFB8C4BC),
        logoOpacity: 0.12,
        linesOpacity: 0.07,
      );
    }
    if (isSepia) {
      // Warm paper bg (#F5EEDB) → sepia-brown
      return const ReaderWatermark(
        tint: Color(0xFF6B5428),
        logoOpacity: 0.11,
        linesOpacity: 0.07,
      );
    }
    // Light / white bg → brand green
    return const ReaderWatermark(
      tint: brandGreen,
      logoOpacity: 0.10,
      linesOpacity: 0.06,
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: linesOpacity,
              child: CustomPaint(
                painter: _WatermarkPainter(color: tint),
              ),
            ),
          ),
          Center(
            child: Opacity(
              opacity: logoOpacity,
              child: Transform.rotate(
                angle: -0.28,
                child: Image.asset(
                  'assets/images/logo_watermark.png',
                  width: 240,
                  fit: BoxFit.contain,
                  color: tint,
                  colorBlendMode: BlendMode.srcATop,
                  errorBuilder: (_, __, ___) {
                    return Image.asset(
                      'assets/images/logo.png',
                      width: 200,
                      fit: BoxFit.contain,
                      color: tint,
                      colorBlendMode: BlendMode.srcATop,
                      errorBuilder: (_, __, ___) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_stories_rounded,
                              size: 110,
                              color: tint,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'গল্পঘর',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: tint,
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WatermarkPainter extends CustomPainter {
  final Color color;

  _WatermarkPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0;

    const spacing = 60.0;
    final diagonal = size.width + size.height;

    for (double i = -size.height; i < diagonal; i += spacing) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WatermarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
