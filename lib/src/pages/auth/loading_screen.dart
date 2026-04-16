import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../services/tips_data.dart';
import '../../theme/pigeon_colors.dart';

/// PIGEON™ — Loading / Tips Screen
/// Displayed between login and entering the app.
/// Shows random tips (like Minecraft loading screen) with animated visuals.
///
/// © 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with TickerProviderStateMixin {
  late PigeonTip _currentTip;
  late AnimationController _progressController;
  late AnimationController _pulseController;
  Timer? _tipTimer;
  int _tipIndex = 0;

  // Curated tips for loading (cycle through 3 tips)
  final List<PigeonTip> _loadingTips = [];

  @override
  void initState() {
    super.initState();

    // Get 3 random tips
    _loadingTips.add(TipsData.getRandomTip());
    _loadingTips.add(TipsData.getRandomTipFromCategory(TipCategory.didYouKnow));
    _loadingTips.add(TipsData.getRandomTipFromCategory(TipCategory.feature));
    _currentTip = _loadingTips[0];

    // Progress animation (runs for ~3.5 seconds)
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );

    // Pulse animation for logo
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    // Cycle tips every 1.5 seconds
    _tipTimer = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      if (!mounted) return;
      setState(() {
        _tipIndex = (_tipIndex + 1) % _loadingTips.length;
        _currentTip = _loadingTips[_tipIndex];
      });
    });

    // Start progress and navigate when done
    _progressController.forward();
    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        context.go('/home');
      }
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    _tipTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: dark ? PigeonColors.darkBgBase : PigeonColors.lightBgBase,
      body: Stack(
        children: [
          // ─── Background gradient ─────────────────
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: dark
                      ? [
                          PigeonColors.darkPrimaryBlue.withValues(alpha: 0.08),
                          PigeonColors.darkBgBase,
                        ]
                      : [
                          PigeonColors.lightPrimaryBlue.withValues(alpha: 0.06),
                          PigeonColors.lightBgBase,
                        ],
                ),
              ),
            ),
          ),

          // ─── Animated orbs ─────────────────
          Positioned(
            top: size.height * 0.15,
            left: -40,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  width: 150 + (_pulseController.value * 30),
                  height: 150 + (_pulseController.value * 30),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        PigeonColors.primaryBlue(context).withValues(alpha: 0.08),
                        PigeonColors.primaryBlue(context).withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            bottom: size.height * 0.25,
            right: -30,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  width: 120 + (_pulseController.value * 25),
                  height: 120 + (_pulseController.value * 25),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        PigeonColors.accentPink(context).withValues(alpha: 0.08),
                        PigeonColors.accentPink(context).withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ─── Main content ─────────────────
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 3),

                  // ─── Animated logo ─────────────────
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      final scale = 1.0 + (_pulseController.value * 0.06);
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: Container(
                      width: 100,
                      height: 100,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: PigeonColors.primaryGradient(context),
                        boxShadow: [
                          BoxShadow(
                            color: PigeonColors.primaryBlue(context)
                                .withValues(alpha: 0.45),
                            blurRadius: 40,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/pigeon_icon_hq.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ).animate().scale(
                        duration: 600.ms,
                        curve: Curves.elasticOut,
                      ),

                  const SizedBox(height: 28),

                  // ─── Title ─────────────────
                  Text(
                    'PIGEON',
                    style: GoogleFonts.outfit(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: PigeonColors.textPrimary(context),
                      letterSpacing: 4,
                    ),
                  ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.1),

                  const SizedBox(height: 6),

                  ShaderMask(
                    shaderCallback: (rect) => LinearGradient(
                      colors: [
                        PigeonColors.primaryBlue(context),
                        PigeonColors.accentPink(context),
                      ],
                    ).createShader(rect),
                    child: Text(
                      'Message Smarter. Connect Deeper.',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ).animate(delay: 400.ms).fadeIn(),

                  const Spacer(flex: 2),

                  // ─── Progress bar ─────────────────
                  AnimatedBuilder(
                    animation: _progressController,
                    builder: (context, child) {
                      return Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              height: 4,
                              width: size.width * 0.5,
                              child: LinearProgressIndicator(
                                value: _progressController.value,
                                backgroundColor: PigeonColors.glassFill(context),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color.lerp(
                                    PigeonColors.primaryBlue(context),
                                    PigeonColors.accentPink(context),
                                    _progressController.value,
                                  )!,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Preparing your experience...',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: PigeonColors.textTertiary(context),
                            ),
                          ),
                        ],
                      );
                    },
                  ).animate(delay: 300.ms).fadeIn(),

                  const SizedBox(height: 40),

                  // ─── Tip card (Minecraft-style) ─────────────────
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.15),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: _buildTipCard(context),
                  ),

                  const Spacer(flex: 1),

                  // ─── Footer ─────────────────
                  Text(
                    'PV-2.5 Fantail · KarthiX Labs',
                    style: GoogleFonts.dmMono(
                      fontSize: 11,
                      color: PigeonColors.textTertiary(context)
                          .withValues(alpha: 0.5),
                    ),
                  ).animate(delay: 600.ms).fadeIn(),

                  SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final categoryLabel = TipsData.getCategoryLabel(_currentTip.category);
    final categoryColor = _getCategoryColor(context, _currentTip.category);

    return Container(
      key: ValueKey('tip_$_tipIndex'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: dark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.white.withValues(alpha: 0.60),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: categoryColor.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: categoryColor.withValues(alpha: 0.08),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Category badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: categoryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$categoryLabel ${_currentTip.emoji}',
              style: GoogleFonts.outfit(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: categoryColor,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _currentTip.text,
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 13.5,
              color: PigeonColors.textSecondary(context),
              height: 1.5,
            ),
          ),
        ],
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
