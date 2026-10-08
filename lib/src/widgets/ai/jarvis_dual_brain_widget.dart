import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';

/// 🧠 Jarvis Dual-Brain Synapse™
/// Visualizes AI cognition through real-time animated hemispheres:
/// - Left: Creative Empathy (Quantum Cyan #00E5FF)
/// - Right: Analytical Logic (Neural Violet #8B5CF6)
/// Connected by a pulsating quantum synapse bridge.
class JarvisDualBrainWidget extends StatefulWidget {
  final String activeHemisphere; // 'creative' | 'analytical' | 'idle'
  final bool isThinking;
  final VoidCallback? onTap;

  const JarvisDualBrainWidget({
    super.key,
    this.activeHemisphere = 'idle',
    this.isThinking = false,
    this.onTap,
  });

  @override
  State<JarvisDualBrainWidget> createState() => _JarvisDualBrainWidgetState();
}

class _JarvisDualBrainWidgetState extends State<JarvisDualBrainWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  static const Color quantumCyan = Color(0xFF00E5FF);
  static const Color neuralViolet = Color(0xFF8B5CF6);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCreative = widget.activeHemisphere == 'creative';
    final isAnalytical = widget.activeHemisphere == 'analytical';
    final isIdle = widget.activeHemisphere == 'idle';

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final pulseVal = _pulseController.value;
          final spread = 2.0 + (pulseVal * 10.0);

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: const Color(0xFF0B1021).withValues(alpha: 0.85),
              border: Border.all(
                color: isCreative
                    ? quantumCyan.withValues(alpha: 0.5 + (pulseVal * 0.4))
                    : isAnalytical
                        ? neuralViolet.withValues(alpha: 0.5 + (pulseVal * 0.4))
                        : Colors.white.withValues(alpha: 0.12),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isCreative
                      ? quantumCyan.withValues(alpha: 0.25)
                      : isAnalytical
                          ? neuralViolet.withValues(alpha: 0.25)
                          : const Color(0xFF1E293B).withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: widget.isThinking ? spread : 1.0,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top status bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.isThinking
                                ? (isCreative ? quantumCyan : neuralViolet)
                                : Colors.greenAccent,
                            boxShadow: [
                              BoxShadow(
                                color: widget.isThinking
                                    ? (isCreative ? quantumCyan : neuralViolet)
                                    : Colors.greenAccent,
                                blurRadius: 6,
                              )
                            ],
                          ),
                        ),
                        const Gap(8),
                        Text(
                          widget.isThinking
                              ? 'SYNAPSE COGNITION ACTIVE'
                              : 'DUAL-BRAIN SYNAPSE™ READY',
                          style: GoogleFonts.dmMono(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      isCreative
                          ? 'EMPATHY CORE'
                          : isAnalytical
                              ? 'LOGIC MATRIX'
                              : 'ONLINE',
                      style: GoogleFonts.dmMono(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: isCreative
                            ? quantumCyan
                            : isAnalytical
                                ? neuralViolet
                                : Colors.white38,
                      ),
                    ),
                  ],
                ),
                const Gap(16),

                // Hemispheres & Synapse Bridge
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Creative Empathy Hemisphere (Left)
                    _buildHemisphere(
                      label: 'CREATIVE',
                      sublabel: 'Empathy Core',
                      icon: Icons.psychology_alt_rounded,
                      color: quantumCyan,
                      isActive: isCreative || (isIdle && widget.isThinking),
                      opacity: isAnalytical ? 0.35 : 1.0,
                      pulse: isCreative ? spread : 2.0,
                    ),

                    // Quantum Synapse Bridge
                    Expanded(
                      child: Container(
                        height: 24,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        child: CustomPaint(
                          painter: _SynapseBridgePainter(
                            pulse: pulseVal,
                            isThinking: widget.isThinking,
                            activeColor: isCreative
                                ? quantumCyan
                                : isAnalytical
                                    ? neuralViolet
                                    : Colors.white54,
                          ),
                        ),
                      ),
                    ),

                    // Analytical Logic Hemisphere (Right)
                    _buildHemisphere(
                      label: 'ANALYTICAL',
                      sublabel: 'Logic Matrix',
                      icon: Icons.hub_rounded,
                      color: neuralViolet,
                      isActive: isAnalytical || (isIdle && widget.isThinking),
                      opacity: isCreative ? 0.35 : 1.0,
                      pulse: isAnalytical ? spread : 2.0,
                    ),
                  ],
                ),
                const Gap(12),

                // Ambient Sub-indicator
                Text(
                  isCreative
                      ? 'Synthesizing nuanced human empathy, tone & poetic dialogue'
                      : isAnalytical
                          ? 'Executing computational logic, structured algorithms & facts'
                          : 'Tap to calibrate Jarvis Neural Intelligence',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: Colors.white54,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHemisphere({
    required String label,
    required String sublabel,
    required IconData icon,
    required Color color,
    required bool isActive,
    required double opacity,
    required double pulse,
  }) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: opacity,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: 0.35),
                  color.withValues(alpha: 0.05),
                ],
              ),
              border: Border.all(
                color: color.withValues(alpha: isActive ? 0.9 : 0.3),
                width: isActive ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: isActive ? 0.45 : 0.1),
                  blurRadius: 14,
                  spreadRadius: isActive ? pulse : 0,
                ),
              ],
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const Gap(6),
          Text(
            label,
            style: GoogleFonts.dmMono(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: color,
            ),
          ),
          Text(
            sublabel,
            style: GoogleFonts.dmSans(
              fontSize: 9,
              color: Colors.white54,
            ),
          ),
        ],
      ),
    );
  }
}

class _SynapseBridgePainter extends CustomPainter {
  final double pulse;
  final bool isThinking;
  final Color activeColor;

  _SynapseBridgePainter({
    required this.pulse,
    required this.isThinking,
    required this.activeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = activeColor.withValues(alpha: 0.25)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final centerY = size.height / 2;
    final path = Path();
    path.moveTo(0, centerY);

    // Sine wave oscillations representing neural firing
    final freq = isThinking ? 4.0 : 2.0;
    final amp = isThinking ? 6.0 : 2.0;
    for (double x = 0; x <= size.width; x += 2) {
      final y = centerY + math.sin((x / size.width * freq * math.pi * 2) + (pulse * math.pi * 2)) * amp;
      path.lineTo(x, y);
    }
    canvas.drawPath(path, paint);

    // Glowing energy packet traveling across bridge
    final packetX = size.width * ((pulse + 0.2) % 1.0);
    final packetY = centerY + math.sin((packetX / size.width * freq * math.pi * 2) + (pulse * math.pi * 2)) * amp;
    final packetPaint = Paint()
      ..color = activeColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4.0);
    canvas.drawCircle(Offset(packetX, packetY), 3.0, packetPaint);
  }

  @override
  bool shouldRepaint(covariant _SynapseBridgePainter oldDelegate) => true;
}
