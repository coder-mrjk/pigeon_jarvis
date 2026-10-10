import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// ⚡ PIGEON™ — Realistic Quantum Singularity Portal Transition
/// A cinematic dimensional warp animation when entering the JARVIS Multiverse.
/// Features: Expanding neon rings, neural vortex blur, particle shockwave,
/// and chromatic aberration dissolve.
class MultiversePortalRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  MultiversePortalRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 1200),
          reverseTransitionDuration: const Duration(milliseconds: 600),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return QuantumSingularityPortal(
              animation: animation,
              child: child,
            );
          },
        );
}

/// Helper for GoRouter CustomTransitionPage
CustomTransitionPage<void> buildQuantumSingularityPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 1000),
    reverseTransitionDuration: const Duration(milliseconds: 500),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return QuantumSingularityPortal(
        animation: animation,
        child: child,
      );
    },
  );
}

class QuantumSingularityPortal extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;

  const QuantumSingularityPortal({
    super.key,
    required this.animation,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final center = Offset(size.width / 2, size.height / 2);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;

        // Phase 1: 0.0 - 0.3 → Portal opens (rings expand, vortex intensifies)
        // Phase 2: 0.3 - 0.7 → Shockwave blast, content starts appearing
        // Phase 3: 0.7 - 1.0 → Content fully materializes, effects fade

        final portalOpen = Curves.easeInOutCubic.transform(
          (t / 0.4).clamp(0.0, 1.0),
        );
        final shockwave = Curves.easeOutExpo.transform(
          ((t - 0.2) / 0.5).clamp(0.0, 1.0),
        );
        final contentFade = Curves.easeOutCubic.transform(
          ((t - 0.35) / 0.65).clamp(0.0, 1.0),
        );
        final ringFade = 1.0 - Curves.easeInCubic.transform(
          ((t - 0.6) / 0.4).clamp(0.0, 1.0),
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            // Background darkening
            Container(
              color: Color.lerp(
                Colors.black,
                const Color(0xFF070B1A),
                contentFade,
              ),
            ),

            // Content with scale + fade materialization
            Transform.scale(
              scale: 0.85 + (contentFade * 0.15),
              child: Opacity(
                opacity: contentFade,
                child: child,
              ),
            ),

            // Quantum singularity rings overlay
            if (ringFade > 0.01)
              IgnorePointer(
                child: CustomPaint(
                  size: size,
                  painter: _QuantumRingsPainter(
                    center: center,
                    progress: portalOpen,
                    shockwave: shockwave,
                    opacity: ringFade,
                    maxRadius: size.longestSide,
                  ),
                ),
              ),

            // Radial gradient shockwave blast
            if (shockwave > 0.01 && shockwave < 0.95)
              IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: shockwave * 2.0,
                      colors: [
                        Colors.transparent,
                        const Color(0xFF00E5FF).withValues(
                          alpha: (1.0 - shockwave) * 0.35,
                        ),
                        const Color(0xFF8B5CF6).withValues(
                          alpha: (1.0 - shockwave) * 0.2,
                        ),
                        Colors.transparent,
                      ],
                      stops: [
                        0.0,
                        (shockwave * 0.5).clamp(0.0, 0.4),
                        (shockwave * 0.7).clamp(0.4, 0.7),
                        1.0,
                      ],
                    ),
                  ),
                ),
              ),

            // Central bright flash at peak
            if (t > 0.15 && t < 0.55)
              IgnorePointer(
                child: Center(
                  child: Container(
                    width: 3 + (portalOpen * 600),
                    height: 3 + (portalOpen * 600),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(
                            alpha: (1.0 - portalOpen) * 0.7,
                          ),
                          const Color(0xFF00E5FF).withValues(
                            alpha: (1.0 - portalOpen) * 0.3,
                          ),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // Particle scatter effect
            if (shockwave > 0.1 && ringFade > 0.1)
              IgnorePointer(
                child: CustomPaint(
                  size: size,
                  painter: _ParticleShockwavePainter(
                    center: center,
                    progress: shockwave,
                    opacity: ringFade,
                    maxRadius: size.longestSide * 0.8,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Paints expanding concentric neon rings emanating from the center
class _QuantumRingsPainter extends CustomPainter {
  final Offset center;
  final double progress;
  final double shockwave;
  final double opacity;
  final double maxRadius;

  _QuantumRingsPainter({
    required this.center,
    required this.progress,
    required this.shockwave,
    required this.opacity,
    required this.maxRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const ringCount = 5;
    for (int i = 0; i < ringCount; i++) {
      final phase = (i / ringCount);
      final ringProgress = (progress - phase * 0.15).clamp(0.0, 1.0);
      if (ringProgress <= 0) continue;

      final radius = ringProgress * maxRadius * (0.3 + phase * 0.15);
      final ringOpacity = opacity * (1.0 - ringProgress) * 0.6;
      if (ringOpacity <= 0) continue;

      final isCyan = i.isEven;
      final color = isCyan
          ? const Color(0xFF00E5FF).withValues(alpha: ringOpacity)
          : const Color(0xFF8B5CF6).withValues(alpha: ringOpacity);

      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 + (1.0 - ringProgress) * 3.0
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          4 + ringProgress * 8,
        );

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _QuantumRingsPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      opacity != oldDelegate.opacity;
}

/// Paints scattered particles flying outward from shockwave origin
class _ParticleShockwavePainter extends CustomPainter {
  final Offset center;
  final double progress;
  final double opacity;
  final double maxRadius;

  _ParticleShockwavePainter({
    required this.center,
    required this.progress,
    required this.opacity,
    required this.maxRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(42); // Deterministic for consistent frame renders
    const particleCount = 24;

    for (int i = 0; i < particleCount; i++) {
      final angle = (i / particleCount) * 2 * pi + rng.nextDouble() * 0.5;
      final speed = 0.5 + rng.nextDouble() * 0.5;
      final dist = progress * maxRadius * speed;
      final particleOpacity = opacity * (1.0 - progress) * 0.8;
      if (particleOpacity <= 0.01) continue;

      final px = center.dx + cos(angle) * dist;
      final py = center.dy + sin(angle) * dist;

      final isCyan = i % 3 != 0;
      final color = isCyan
          ? const Color(0xFF00E5FF).withValues(alpha: particleOpacity)
          : const Color(0xFF8B5CF6).withValues(alpha: particleOpacity);

      final paint = Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      final particleSize = 1.5 + rng.nextDouble() * 2.5;
      canvas.drawCircle(Offset(px, py), particleSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticleShockwavePainter oldDelegate) =>
      progress != oldDelegate.progress ||
      opacity != oldDelegate.opacity;
}
