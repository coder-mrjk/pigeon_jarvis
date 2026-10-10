import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'jarvis_logo_widget.dart';

/// ⚡ PIGEON™ 2.0 — 10-Second Hyper-Cinematic Multiverse Warp Portal
/// A video-like procedural animation sequence transporting the user from Pigeon Core
/// into the JARVIS Multiverse Command Deck.
///
/// Features:
/// - 10-second high-precision telemetry countdown (0.0s -> 10.0s)
/// - Gravitational inward particle collapse -> Relativistic hyperspace warp streaks
/// - Counter-rotating holographic quantum event horizon rings
/// - Real-time terminal diagnostic telemetry stream
/// - Blinding quantum supernova white-flash transition into /ai
class MultiverseWarpPortalScreen extends StatefulWidget {
  /// Controls session-level warp skipping
  static bool hasWarpedThisSession = false;

  const MultiverseWarpPortalScreen({super.key});

  @override
  State<MultiverseWarpPortalScreen> createState() => _MultiverseWarpPortalScreenState();
}

class _MultiverseWarpPortalScreenState extends State<MultiverseWarpPortalScreen>
    with TickerProviderStateMixin {
  late AnimationController _sequenceController;
  late AnimationController _ringRotationController;
  late AnimationController _pulseController;
  Timer? _tickerTimer;
  double _elapsedSeconds = 0.0;
  static const double _totalDurationSeconds = 10.0;

  // Telemetry log lines
  final List<_TelemetryLine> _telemetryLogs = [];

  @override
  void initState() {
    super.initState();

    // 10-second master sequence animation
    _sequenceController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );

    // Continuous ring rotation
    _ringRotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    // Singularity breathing pulse
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _sequenceController.forward();

    // 50ms interval high-resolution timer for smooth telemetry & countdown
    _tickerTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!mounted) return;
      setState(() {
        _elapsedSeconds = (_sequenceController.value * _totalDurationSeconds);
        _updateTelemetryLogs(_elapsedSeconds);
      });

      if (_sequenceController.isCompleted) {
        timer.cancel();
        _completeWarp();
      }
    });

    _sequenceController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _completeWarp();
      }
    });
  }

  void _updateTelemetryLogs(double seconds) {
    if (seconds >= 0.2 && !_hasLog('[INIT] INITIATING DIMENSIONAL MULTIVERSE WARP')) {
      _addLog('[INIT] INITIATING DIMENSIONAL MULTIVERSE WARP', const Color(0xFF00E5FF));
    }
    if (seconds >= 2.0 && !_hasLog('[CALIB] QUANTUM SYNAPSE ALIGNMENT: 34%')) {
      _addLog('[CALIB] QUANTUM SYNAPSE ALIGNMENT: 34% (NEURAL BRIDGE ESTABLISHED)', const Color(0xFF00E5FF));
    }
    if (seconds >= 4.2 && !_hasLog('[SYNC] DUAL-BRAIN HEMISPHERES SYNCED')) {
      _addLog('[SYNC] DUAL-BRAIN HEMISPHERES SYNCED (EMPATHY + LOGIC)', const Color(0xFF8B5CF6));
    }
    if (seconds >= 6.5 && !_hasLog('[KX-CORE] KARTHIX LABS KX-CORE ONLINE')) {
      _addLog('[KX-CORE] KARTHIX LABS KX-CORE ONLINE: ZERO-LATENCY LINK ACTIVE', const Color(0xFFE91E8C));
    }
    if (seconds >= 8.8 && !_hasLog('[DOCK] ENTERING JARVIS COMMAND REALM')) {
      _addLog('[DOCK] ENTERING JARVIS COMMAND REALM... 100% COMPLETE', const Color(0xFF00E5FF));
    }
  }

  bool _hasLog(String prefix) {
    return _telemetryLogs.any((l) => l.text.startsWith(prefix));
  }

  void _addLog(String text, Color color) {
    _telemetryLogs.add(_TelemetryLine(text: text, color: color));
    if (_telemetryLogs.length > 5) {
      _telemetryLogs.removeAt(0);
    }
  }

  void _completeWarp() {
    MultiverseWarpPortalScreen.hasWarpedThisSession = true;
    if (mounted) {
      context.go('/ai');
    }
  }

  @override
  void dispose() {
    _tickerTimer?.cancel();
    _sequenceController.dispose();
    _ringRotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final progress = _sequenceController.value;
    final remainingSeconds = max(0.0, _totalDurationSeconds - _elapsedSeconds);

    // Flash burst in the last 0.8 seconds (progress > 0.92)
    final flashOpacity = progress > 0.92
        ? Curves.easeIn.transform(((progress - 0.92) / 0.08).clamp(0.0, 1.0))
        : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFF030712),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ─── 1. Deep Space Singularity Background ───
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.2,
                colors: [
                  Color(0xFF0E1A38),
                  Color(0xFF070B1A),
                  Color(0xFF02040A),
                ],
              ),
            ),
          ),

          // ─── 2. Relativistic Particle Warp Field ───
          CustomPaint(
            size: size,
            painter: _WarpParticleFieldPainter(
              progress: progress,
              pulse: _pulseController.value,
            ),
          ),

          // ─── 3. Concentric Quantum Event Horizon Rings ───
          Center(
            child: AnimatedBuilder(
              animation: _ringRotationController,
              builder: (context, _) {
                return CustomPaint(
                  size: const Size(380, 380),
                  painter: _EventHorizonRingsPainter(
                    rotation: _ringRotationController.value * 2 * pi,
                    progress: progress,
                    pulse: _pulseController.value,
                  ),
                );
              },
            ),
          ),

          // ─── 4. Central Singularity Core & JARVIS Hologram ───
          Center(
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, _) {
                final scale = 0.90 + (_pulseController.value * 0.18) + (progress * 0.25);
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00E5FF).withValues(alpha: 0.45 + (progress * 0.45)),
                          blurRadius: 50 + (progress * 40),
                          spreadRadius: 10 + (progress * 15),
                        ),
                        BoxShadow(
                          color: const Color(0xFF8B5CF6).withValues(alpha: 0.35 + (progress * 0.35)),
                          blurRadius: 80,
                          spreadRadius: 15,
                        ),
                      ],
                    ),
                    child: Center(
                      child: JarvisLogoWidget(
                        size: 95,
                        isAnimated: true,
                        isGlowing: true,
                        glowColor: Color.lerp(
                          const Color(0xFF00E5FF),
                          const Color(0xFFE91E8C),
                          progress,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ─── 5. Top Telemetry Header ───
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF00E5FF),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFF00E5FF),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'KARTHIX LABS // KX-CORE',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.orbitron(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                    color: const Color(0xFF00E5FF),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'WARP ${(1.0 + (progress * 8.9)).toStringAsFixed(1)}',
                          style: GoogleFonts.orbitron(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.0,
                            color: const Color(0xFF8B5CF6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Neon Calibration Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        height: 3,
                        width: double.infinity,
                        color: Colors.white.withValues(alpha: 0.1),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: progress.clamp(0.0, 1.0),
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF00E5FF),
                                    Color(0xFF8B5CF6),
                                    Color(0xFFE91E8C),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ─── 6. Bottom Cinematic Telemetry & Controls ───
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Live Terminal Logs Feed
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF00E5FF).withValues(alpha: 0.25),
                          width: 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00E5FF).withValues(alpha: 0.08),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'SYNAPSE TELEMETRY STREAM',
                                style: GoogleFonts.orbitron(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                  color: Colors.white.withValues(alpha: 0.6),
                                ),
                              ),
                              Text(
                                '${(progress * 100).toInt()}%',
                                style: GoogleFonts.orbitron(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF00E5FF),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ..._telemetryLogs.map((log) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                log.text,
                                style: GoogleFonts.firaCode(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: log.color,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Countdown & Skip Jump Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Countdown timer display
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF070B1A).withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: const Color(0xFF8B5CF6).withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.timelapse_rounded,
                                size: 14,
                                color: Color(0xFF00E5FF),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'ENTERING: ${remainingSeconds.toStringAsFixed(1)}s',
                                style: GoogleFonts.orbitron(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Skip Jump Button (instant override)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _completeWarp,
                                borderRadius: BorderRadius.circular(24),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFF00E5FF).withValues(alpha: 0.25),
                                        const Color(0xFF8B5CF6).withValues(alpha: 0.25),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: const Color(0xFF00E5FF).withValues(alpha: 0.5),
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'ENTER NOW',
                                        style: GoogleFonts.orbitron(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.5,
                                          color: const Color(0xFF00E5FF),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.fast_forward_rounded,
                                        size: 14,
                                        color: Color(0xFF00E5FF),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ─── 7. Supernova Hyperspace Flash at Completion ───
          if (flashOpacity > 0.01)
            IgnorePointer(
              child: Container(
                color: Colors.white.withValues(alpha: flashOpacity),
              ),
            ),
        ],
      ),
    );
  }
}

class _TelemetryLine {
  final String text;
  final Color color;
  const _TelemetryLine({required this.text, required this.color});
}

/// Custom painter rendering relativistic star warp streaks
class _WarpParticleFieldPainter extends CustomPainter {
  final double progress;
  final double pulse;

  static final List<_WarpParticle> _particles = List.generate(120, (i) {
    final rand = Random(i * 997);
    return _WarpParticle(
      angle: rand.nextDouble() * 2 * pi,
      baseRadius: 20 + rand.nextDouble() * 320,
      speed: 0.6 + rand.nextDouble() * 1.8,
      size: 1.2 + rand.nextDouble() * 2.5,
      hue: (i % 3 == 0)
          ? const Color(0xFF00E5FF)
          : (i % 3 == 1)
              ? const Color(0xFF8B5CF6)
              : const Color(0xFFE91E8C),
    );
  });

  _WarpParticleFieldPainter({required this.progress, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.longestSide * 0.75;

    for (final p in _particles) {
      // Dynamic warp distance based on timeline progress
      final speedMultiplier = 1.0 + (progress * 6.0);
      final currentDist = (p.baseRadius + (progress * maxRadius * p.speed * speedMultiplier)) % maxRadius;

      // In early phase (0 to 0.3), pull inwards, then violently expand outwards
      final effectiveDist = progress < 0.25
          ? p.baseRadius * (1.0 - (progress * 1.5))
          : currentDist;

      final x = center.dx + cos(p.angle) * effectiveDist;
      final y = center.dy + sin(p.angle) * effectiveDist;

      // Tail streak for relativistic warp effect
      final streakLength = (progress * 35.0 * p.speed).clamp(2.0, 70.0);
      final tailX = center.dx + cos(p.angle) * (effectiveDist - streakLength);
      final tailY = center.dy + sin(p.angle) * (effectiveDist - streakLength);

      final paint = Paint()
        ..color = p.hue.withValues(alpha: (0.4 + (progress * 0.6)).clamp(0.0, 1.0))
        ..strokeWidth = p.size * (1.0 + (progress * 0.5))
        ..strokeCap = StrokeCap.round;

      if (progress > 0.3) {
        canvas.drawLine(Offset(tailX, tailY), Offset(x, y), paint);
      } else {
        canvas.drawCircle(Offset(x, y), p.size, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WarpParticleFieldPainter oldDelegate) => true;
}

class _WarpParticle {
  final double angle;
  final double baseRadius;
  final double speed;
  final double size;
  final Color hue;

  const _WarpParticle({
    required this.angle,
    required this.baseRadius,
    required this.speed,
    required this.size,
    required this.hue,
  });
}

/// Custom painter for spinning holographic quantum event horizon rings
class _EventHorizonRingsPainter extends CustomPainter {
  final double rotation;
  final double progress;
  final double pulse;

  _EventHorizonRingsPainter({
    required this.rotation,
    required this.progress,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Inner ring (Cyan, clockwise)
    final innerPaint = Paint()
      ..color = const Color(0xFF00E5FF).withValues(alpha: 0.7 + (pulse * 0.3))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    _drawDashedCircle(canvas, center, 95 + (pulse * 8), 24, rotation, innerPaint);

    // Middle ring (Neural Violet, counter-clockwise)
    final midPaint = Paint()
      ..color = const Color(0xFF8B5CF6).withValues(alpha: 0.6 + (pulse * 0.2))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    _drawDashedCircle(canvas, center, 135 + (pulse * 12), 36, -rotation * 1.3, midPaint);

    // Outer quantum ring (Neon Pink/Cyan, clockwise)
    final outerPaint = Paint()
      ..color = Color.lerp(
        const Color(0xFFE91E8C),
        const Color(0xFF00E5FF),
        pulse,
      )!.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    _drawDashedCircle(canvas, center, 175 + (pulse * 16), 48, rotation * 0.8, outerPaint);
  }

  void _drawDashedCircle(
    Canvas canvas,
    Offset center,
    double radius,
    int segments,
    double startAngle,
    Paint paint,
  ) {
    final arcAngle = (2 * pi / segments) * 0.55;
    final gapAngle = (2 * pi / segments) * 0.45;

    for (int i = 0; i < segments; i++) {
      final currentAngle = startAngle + (i * (arcAngle + gapAngle));
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        currentAngle,
        arcAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EventHorizonRingsPainter oldDelegate) => true;
}
