import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';

/// 🌊 Pulse Wave Voice™
/// Replaces flat green voice-note bars with an emotion-coded dynamic holographic soundwave visualizer:
/// - 40 dynamic energy bars
/// - Warm Amber (#F59E0B) for high-energy emphatic vocal peaks
/// - Quantum Cyan (#00E5FF) for calmer, steady vocal troughs
/// - Shimmer wave sweep during playback & recording
class PulseWaveVoiceWidget extends StatefulWidget {
  final Duration duration;
  final bool isRecording;
  final bool isPlaying;
  final ValueChanged<bool>? onPlayToggle;

  const PulseWaveVoiceWidget({
    super.key,
    this.duration = const Duration(seconds: 42),
    this.isRecording = false,
    this.isPlaying = false,
    this.onPlayToggle,
  });

  @override
  State<PulseWaveVoiceWidget> createState() => _PulseWaveVoiceWidgetState();
}

class _PulseWaveVoiceWidgetState extends State<PulseWaveVoiceWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;
  late List<double> _barAmplitudes;

  static const Color warmAmber = Color(0xFFF59E0B);
  static const Color quantumCyan = Color(0xFF00E5FF);

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    // Generate 40 deterministic pseudo-audio bars with emotional peaks
    final rng = math.Random(1337);
    _barAmplitudes = List.generate(40, (i) {
      final base = 0.2 + (rng.nextDouble() * 0.7);
      // Create natural speech cadence clusters
      final envelope = math.sin((i / 40.0) * math.pi);
      return (base * envelope).clamp(0.15, 1.0);
    });
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final mins = d.inMinutes.toString().padLeft(2, '0');
    final secs = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0B132B).withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: widget.isRecording
              ? warmAmber.withValues(alpha: 0.6)
              : quantumCyan.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.isRecording
                ? warmAmber.withValues(alpha: 0.2)
                : quantumCyan.withValues(alpha: 0.15),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Play/Pause or Mic Icon
              GestureDetector(
                onTap: () => widget.onPlayToggle?.call(!widget.isPlaying),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: widget.isRecording
                          ? [warmAmber, Colors.deepOrange]
                          : [quantumCyan, const Color(0xFF3B82F6)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (widget.isRecording ? warmAmber : quantumCyan)
                            .withValues(alpha: 0.4),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Icon(
                    widget.isRecording
                        ? Icons.fiber_manual_record_rounded
                        : widget.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const Gap(12),

              // 40-Bar Soundwave Visualizer
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: AnimatedBuilder(
                    animation: _waveController,
                    builder: (context, _) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: List.generate(_barAmplitudes.length, (index) {
                          final baseAmp = _barAmplitudes[index];
                          final waveOffset = (_waveController.value * 40).floor();
                          final isHighEnergy = baseAmp > 0.65;

                          // Pulse animation if recording or playing
                          final dynamicAmp = (widget.isPlaying || widget.isRecording)
                              ? (baseAmp * (0.8 + 0.4 * math.sin((index + waveOffset) * 0.5)))
                                  .clamp(0.15, 1.0)
                              : baseAmp;

                          final barColor = isHighEnergy ? warmAmber : quantumCyan;

                          return Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 1.0),
                              height: 36 * dynamicAmp,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    barColor.withValues(alpha: 0.6),
                                    barColor,
                                  ],
                                ),
                                boxShadow: [
                                  if (isHighEnergy)
                                    BoxShadow(
                                      color: warmAmber.withValues(alpha: 0.35),
                                      blurRadius: 4,
                                    ),
                                ],
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ),
              ),
              const Gap(12),

              // Duration HUD
              Text(
                _formatDuration(widget.duration),
                style: GoogleFonts.dmMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: widget.isRecording ? warmAmber : quantumCyan,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
