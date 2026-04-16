import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/tips_data.dart';
import '../theme/pigeon_colors.dart';

/// PIGEON™ — Tip Overlay Widget
/// A dismissible "Did You Know?" tip that appears as an overlay.
/// Non-intrusive — shows randomly (~10% chance per app resume or screen load),
/// auto-dismisses after 6 seconds, and can be swiped away.
///
/// © 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.
class TipOverlayWidget extends StatefulWidget {
  final VoidCallback? onDismiss;

  const TipOverlayWidget({super.key, this.onDismiss});

  @override
  State<TipOverlayWidget> createState() => _TipOverlayWidgetState();

  /// Show a tip overlay on top of a given context.
  /// Returns true if a tip was shown (random chance), false otherwise.
  /// Uses a ~10% chance to avoid annoying users.
  static bool maybeShowTip(BuildContext context) {
    final random = Random();
    // ~33% chance to show a tip
    if (random.nextInt(3) != 0) return false;

    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => TipOverlayWidget(
        onDismiss: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
    return true;
  }

  /// Show a tip overlay guaranteed (100% chance).
  static void showTip(BuildContext context) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => TipOverlayWidget(
        onDismiss: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }
}

class _TipOverlayWidgetState extends State<TipOverlayWidget>
    with SingleTickerProviderStateMixin {
  late final PigeonTip _tip;
  Timer? _autoDismiss;

  @override
  void initState() {
    super.initState();
    _tip = TipsData.getRandomTip();

    // Auto-dismiss after 6 seconds
    _autoDismiss = Timer(const Duration(seconds: 6), () {
      if (mounted) widget.onDismiss?.call();
    });
  }

  @override
  void dispose() {
    _autoDismiss?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final categoryLabel = TipsData.getCategoryLabel(_tip.category);
    final categoryColor = _getCategoryColor(context, _tip.category);

    return Positioned(
      bottom: MediaQuery.of(context).padding.bottom + 80,
      left: 20,
      right: 20,
      child: GestureDetector(
        onVerticalDragEnd: (details) {
          if (details.primaryVelocity != null &&
              details.primaryVelocity! > 200) {
            widget.onDismiss?.call();
          }
        },
        onTap: () => widget.onDismiss?.call(),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: dark
                    ? PigeonColors.darkBgBase.withValues(alpha: 0.85)
                    : Colors.white.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: categoryColor.withValues(alpha: 0.30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: dark
                        ? Colors.black.withValues(alpha: 0.35)
                        : categoryColor.withValues(alpha: 0.12),
                    blurRadius: 25,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Emoji circle
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: categoryColor.withValues(alpha: 0.12),
                      border: Border.all(
                        color: categoryColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _tip.emoji,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          categoryLabel,
                          style: GoogleFonts.outfit(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: categoryColor,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _tip.text,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: PigeonColors.textPrimary(context),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Close button
                  Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: PigeonColors.textTertiary(context),
                  ),
                ],
              ),
            ),
          ),
        )
            .animate()
            .slideY(begin: 1.0, duration: 400.ms, curve: Curves.easeOutCubic)
            .fadeIn(duration: 300.ms),
      ),
    );
  }

  Color _getCategoryColor(BuildContext context, TipCategory category) {
    switch (category) {
      case TipCategory.didYouKnow:
        return PigeonColors.primaryBlue(context);
      case TipCategory.tip:
        return PigeonColors.green(context);
      case TipCategory.shortcut:
        return PigeonColors.violet(context);
      case TipCategory.feature:
        return PigeonColors.accentPink(context);
      case TipCategory.funFact:
        return PigeonColors.amber(context);
    }
  }
}
