import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme_presets.dart';

/// Animated hero background mirroring lms-web's AuthHeroPanel:
/// - Drifting dot grid
/// - 4 sweeping red/gold gradient lines
/// - 4 softly pulsing glowing nodes
class AuthHeroBackground extends StatefulWidget {
  final Color primary;
  final Widget child;

  const AuthHeroBackground({
    super.key,
    required this.primary,
    required this.child,
  });

  @override
  State<AuthHeroBackground> createState() => _AuthHeroBackgroundState();
}

class _AuthHeroBackgroundState extends State<AuthHeroBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Navy gradient base
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  widget.primary,
                  AppThemePresets.primaryDark,
                ],
              ),
            ),
          ),
        ),
        // Animated grid + sweeping lines + pulsing nodes
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _HeroPatternPainter(progress: _controller.value),
                );
              },
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _HeroPatternPainter extends CustomPainter {
  final double progress;

  _HeroPatternPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    _drawDriftingGrid(canvas, size);
    _drawSweepingLines(canvas, size);
    _drawPulsingNodes(canvas, size);
  }

  void _drawDriftingGrid(Canvas canvas, Size size) {
    const spacing = 32.0;
    final offsetX = (progress * spacing * 2) % spacing;
    final offsetY = (progress * spacing) % spacing;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;

    for (double x = -spacing + offsetX; x < size.width + spacing; x += spacing) {
      for (double y = -spacing + offsetY; y < size.height + spacing; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  void _drawSweepingLines(Canvas canvas, Size size) {
    final specs = [
      (yRatio: 0.14, color: AppThemePresets.accentRed, speed: 3.0, phase: 0.0, angle: 0.0),
      (yRatio: 0.24, color: AppThemePresets.accentGold, speed: 2.0, phase: 0.35, angle: 0.0),
      (yRatio: 0.08, color: AppThemePresets.accentGold, speed: 1.5, phase: 0.6, angle: 0.08),
      (yRatio: 0.31, color: AppThemePresets.accentRed, speed: 2.5, phase: 0.8, angle: -0.05),
    ];

    for (final spec in specs) {
      final t = (progress * spec.speed + spec.phase) % 1.0;
      final lineWidth = size.width * 0.9;
      final startX = -lineWidth + (size.width + lineWidth * 2) * t;
      final y = size.height * spec.yRatio;

      canvas.save();
      canvas.translate(size.width / 2, y);
      canvas.rotate(spec.angle);
      canvas.translate(-size.width / 2, -y);

      final rect = Rect.fromLTWH(startX, y, lineWidth, 1.5);
      final paint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            spec.color.withValues(alpha: 0.38),
            Colors.transparent,
          ],
        ).createShader(rect);

      canvas.drawRect(rect, paint);
      canvas.restore();
    }
  }

  void _drawPulsingNodes(Canvas canvas, Size size) {
    final nodes = [
      (x: 0.18, y: 0.11, color: AppThemePresets.accentGold, phase: 0.0),
      (x: 0.82, y: 0.16, color: AppThemePresets.accentRed, phase: 0.25),
      (x: 0.72, y: 0.27, color: Colors.white, phase: 0.5),
      (x: 0.28, y: 0.26, color: AppThemePresets.accentGold, phase: 0.75),
    ];

    for (final node in nodes) {
      final wave = 0.5 + 0.5 * math.sin((progress * 4 + node.phase) * 2 * math.pi);
      final center = Offset(size.width * node.x, size.height * node.y);

      // Soft outer glow
      canvas.drawCircle(
        center,
        4 + wave * 6,
        Paint()..color = node.color.withValues(alpha: 0.08 + wave * 0.14),
      );
      // Core dot
      canvas.drawCircle(
        center,
        2.2 + wave * 0.8,
        Paint()..color = node.color.withValues(alpha: 0.45 + wave * 0.4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeroPatternPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
