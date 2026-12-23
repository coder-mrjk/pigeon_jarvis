import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// The multiverse warp into JARVIS: a short burst of light the first time the
/// tab is opened. Tap to skip; skipped entirely when motion is reduced.
class WarpPortal extends StatefulWidget {
  const WarpPortal({super.key, required this.child});
  final Widget child;

  static bool hasWarped = false;

  @override
  State<WarpPortal> createState() => _WarpPortalState();
}

class _WarpPortalState extends State<WarpPortal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      )..addStatusListener((s) {
        if (s == AnimationStatus.completed) _finish();
      });
  bool _playing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The tab is built off screen by the shell, so wait until it is visible.
    final visible = TickerMode.valuesOf(context).enabled;
    if (!visible || WarpPortal.hasWarped || _playing) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      WarpPortal.hasWarped = true;
      return;
    }
    _playing = true;
    _controller.forward();
  }

  void _finish() {
    WarpPortal.hasWarped = true;
    if (mounted) setState(() => _playing = false);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      if (_playing)
        Positioned.fill(
          child: Semantics(
            label: 'Entering JARVIS. Tap to skip.',
            button: true,
            child: GestureDetector(
              onTap: _finish,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => Opacity(
                  opacity:
                      1 -
                      Curves.easeIn.transform(
                        ((_controller.value - 0.7) / 0.3).clamp(0, 1),
                      ),
                  child: CustomPaint(
                    painter: _WarpPainter(
                      _controller.value,
                      context.tokens.background,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _WarpPainter extends CustomPainter {
  _WarpPainter(this.progress, this.background);
  final double progress;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final center = size.center(Offset.zero);
    final random = Random(7);
    final reach = size.longestSide * 0.75;
    final speed = Curves.easeInCubic.transform(progress);
    for (var i = 0; i < 140; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final start = (random.nextDouble() + speed * 1.6) % 1;
      final direction = Offset(cos(angle), sin(angle));
      final from = center + direction * (start * reach);
      final to = from + direction * (4 + speed * 120 * start);
      canvas.drawLine(
        from,
        to,
        Paint()
          ..color = (i.isEven ? Tokens.quantumCyan : Tokens.neuralViolet)
              .withValues(alpha: 0.3 + 0.7 * start)
          ..strokeWidth = 1 + 2 * start
          ..strokeCap = StrokeCap.round,
      );
    }
    for (var ring = 0; ring < 3; ring++) {
      final r = ((progress + ring / 3) % 1) * reach * 0.6;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Tokens.quantumCyan.withValues(
            alpha: (1 - r / (reach * 0.6)) * 0.6,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_WarpPainter old) => old.progress != progress;
}
