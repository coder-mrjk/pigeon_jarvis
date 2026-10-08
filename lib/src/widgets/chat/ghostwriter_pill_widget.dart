import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../services/ai_byok_service.dart';

/// 💊 Ghostwriter Cyber-Pill™
/// In-composer AI tone transformer hovering above the keyboard.
/// Personas:
/// - 💼 Executive Sharp (Corporate clarity & crisp action items)
/// - ⚡ Cyberpunk Wit (Futuristic banter & telemetry)
/// - 💛 Casual Warm (Empathetic, social & friendly)
class GhostwriterPillWidget extends StatefulWidget {
  final TextEditingController textController;
  final VoidCallback? onTransformed;

  const GhostwriterPillWidget({
    super.key,
    required this.textController,
    this.onTransformed,
  });

  @override
  State<GhostwriterPillWidget> createState() => _GhostwriterPillWidgetState();
}

class _GhostwriterPillWidgetState extends State<GhostwriterPillWidget> {
  bool _isLoading = false;

  Future<void> _transform(String targetTone) async {
    final currentText = widget.textController.text;
    if (currentText.trim().isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final transformed = await AIByokService.instance.transformTone(
        text: currentText,
        targetTone: targetTone,
      );
      widget.textController.text = transformed;
      widget.textController.selection = TextSelection.collapsed(offset: transformed.length);
      widget.onTransformed?.call();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showTonePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF0F172A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: Color(0xFF00E5FF), width: 1.5),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_fix_high_rounded, color: Color(0xFF00E5FF), size: 20),
                const Gap(8),
                Text(
                  'GHOSTWRITER CYBER-PILL™',
                  style: GoogleFonts.dmMono(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const Gap(6),
            Text(
              'Select a neural persona to instantly rewrite your draft:',
              style: GoogleFonts.dmSans(fontSize: 12, color: Colors.white60),
            ),
            const Gap(16),

            // Tone Options
            _buildToneOption(
              icon: Icons.business_center_rounded,
              label: 'Executive Sharp',
              subtitle: 'Corporate clarity & crisp action items',
              color: const Color(0xFF38BDF8),
              onTap: () {
                Navigator.pop(ctx);
                _transform('executive');
              },
            ),
            const Gap(8),
            _buildToneOption(
              icon: Icons.bolt_rounded,
              label: 'Cyberpunk Wit',
              subtitle: 'Futuristic telemetry, neon energy & witty banter',
              color: const Color(0xFF00E5FF),
              onTap: () {
                Navigator.pop(ctx);
                _transform('cyberpunk');
              },
            ),
            const Gap(8),
            _buildToneOption(
              icon: Icons.sentiment_satisfied_alt_rounded,
              label: 'Casual Warm',
              subtitle: 'Soft, friendly, and affectionate for loved ones',
              color: const Color(0xFFF472B6),
              onTap: () {
                Navigator.pop(ctx);
                _transform('casual');
              },
            ),
            const Gap(12),
          ],
        ),
      ),
    );
  }

  Widget _buildToneOption({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: color.withValues(alpha: 0.08),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.2),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.dmSans(fontSize: 11, color: Colors.white60),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: color, size: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _isLoading ? null : _showTonePicker,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFF00E5FF), Color(0xFF8B5CF6)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00E5FF).withValues(alpha: 0.35),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _isLoading
                ? const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                  )
                : const Icon(Icons.auto_fix_high_rounded, color: Colors.black, size: 13),
            const Gap(5),
            Text(
              _isLoading ? 'TRANSFORMING...' : 'GHOSTWRITER™',
              style: GoogleFonts.dmMono(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
