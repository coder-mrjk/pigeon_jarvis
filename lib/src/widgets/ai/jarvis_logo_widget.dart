import 'dart:math';
import 'package:flutter/material.dart';

/// 🧠 PIGEON™ — JARVIS Cyberpunk Vector Logo Widget
/// High-tech vector-rendered neural core featuring quantum cyan and neural violet
/// glowing rings, rotating orbital nodes, and central AI glyph.
/// Designed for zero-distortion, crisp rendering at all sizes with full transparency.
class JarvisLogoWidget extends StatefulWidget {
  final double size;
  final bool isAnimated;
  final bool isGlowing;
  final Color? glowColor;

  const JarvisLogoWidget({
    super.key,
    this.size = 32,
    this.isAnimated = true,
    this.isGlowing = true,
    this.glowColor,
  });

  @override
  State<JarvisLogoWidget> createState() => _JarvisLogoWidgetState();
}

class _JarvisLogoWidgetState extends State<JarvisLogoWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    if (widget.isAnimated) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant JarvisLogoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimated != oldWidget.isAnimated) {
      if (widget.isAnimated) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _JarvisLogoPainter(
              rotation: widget.isAnimated ? _controller.value * 2 * pi : 0.0,
              isGlowing: widget.isGlowing,
              glowColor: widget.glowColor,
            ),
          );
        },
      ),
    );
  }
}

class _JarvisLogoPainter extends CustomPainter {
  final double rotation;
  final bool isGlowing;
  final Color? glowColor;

  _JarvisLogoPainter({
    required this.rotation,
    required this.isGlowing,
    this.glowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    const cyan = Color(0xFF00E5FF);
    const violet = Color(0xFF8B5CF6);

    // 1. Ambient Glow
    if (isGlowing) {
      final glowPaint = Paint()
        ..color = (glowColor ?? cyan).withValues(alpha: 0.25)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.45);
      canvas.drawCircle(center, radius * 0.75, glowPaint);
    }

    // 2. Outer Gradient Ring
    final outerRingPaint = Paint()
      ..shader = const SweepGradient(
        colors: [cyan, violet, cyan],
        stops: [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.92))
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.5, radius * 0.08);
    canvas.drawCircle(center, radius * 0.88, outerRingPaint);

    // 3. Middle Segmented / Dashed Ring
    final middleRadius = radius * 0.68;
    final middleRingPaint = Paint()
      ..color = cyan.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.0, radius * 0.05);

    const segments = 4;
    for (int i = 0; i < segments; i++) {
      final startAngle = rotation + (i * pi / 2) + 0.15;
      const sweepAngle = (pi / 2) - 0.3;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: middleRadius),
        startAngle,
        sweepAngle,
        false,
        middleRingPaint,
      );
    }

    // 4. Orbital Nodes (2 rotating quantum nodes)
    final nodeRadius = max(1.2, radius * 0.07);
    final nodePaint1 = Paint()..color = cyan;
    final nodePaint2 = Paint()..color = violet;

    final n1x = center.dx + cos(rotation) * middleRadius;
    final n1y = center.dy + sin(rotation) * middleRadius;
    canvas.drawCircle(Offset(n1x, n1y), nodeRadius, nodePaint1);

    final n2x = center.dx + cos(rotation + pi) * middleRadius;
    final n2y = center.dy + sin(rotation + pi) * middleRadius;
    canvas.drawCircle(Offset(n2x, n2y), nodeRadius, nodePaint2);

    // 5. Inner Core Ring
    final innerRadius = radius * 0.44;
    final innerPaint = Paint()
      ..color = violet.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.2, radius * 0.06);
    canvas.drawCircle(center, innerRadius, innerPaint);

    // 6. Central Singularity Core Dot
    final corePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, max(1.5, radius * 0.18), corePaint);
  }

  @override
  bool shouldRepaint(covariant _JarvisLogoPainter oldDelegate) =>
      rotation != oldDelegate.rotation ||
      isGlowing != oldDelegate.isGlowing ||
      glowColor != oldDelegate.glowColor;
}
