import 'package:flutter/material.dart';

/// ⚡ Multiverse Portal Page Transition
/// Implements a cinematic quantum warp animation when transitioning into the JARVIS Cyberpunk realm.
class MultiversePortalRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  MultiversePortalRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 650),
          reverseTransitionDuration: const Duration(milliseconds: 450),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            );

            return AnimatedBuilder(
              animation: curved,
              builder: (context, _) {
                final scale = 0.85 + (curved.value * 0.15);
                final opacity = curved.value.clamp(0.0, 1.0);

                return Transform.scale(
                  scale: scale,
                  child: Opacity(
                    opacity: opacity,
                    child: Stack(
                      children: [
                        child,
                        // Quantum warp shockwave overlay (fades out as warp finishes)
                        if (curved.value < 0.9)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    center: Alignment.center,
                                    radius: curved.value * 1.5,
                                    colors: [
                                      const Color(0xFF00E5FF).withValues(
                                          alpha: (1.0 - curved.value) * 0.45),
                                      const Color(0xFF8B5CF6).withValues(
                                          alpha: (1.0 - curved.value) * 0.25),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
}
