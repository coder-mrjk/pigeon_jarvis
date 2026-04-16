import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../theme/pigeon_colors.dart';
import '../../state/auth_state.dart';

/// PIGEON Splash Screen — Animated logo intro with glass design
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2200), () async {
      if (!mounted) return;
      
      final authStatus = ref.read(authProvider);
      
      if (authStatus == AuthStatus.authenticated) {
        context.go('/loading');
      } else if (authStatus == AuthStatus.needsOnboarding) {
        context.go('/onboarding');
      } else {
        // Check if user has seen the welcome booklet
        final prefs = await SharedPreferences.getInstance();
        final hasSeenBooklet = prefs.getBool('hasSeenWelcomeBooklet') ?? false;
        
        if (mounted) {
          if (hasSeenBooklet) {
            context.go('/login');
          } else {
            context.go('/welcome');
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              PigeonColors.primaryBlue(context).withValues(alpha: 0.15),
              PigeonColors.accentPink(context).withValues(alpha: 0.06),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo icon with gradient glow
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: PigeonColors.primaryBlue(context)
                          .withValues(alpha: 0.4),
                      blurRadius: 50,
                      spreadRadius: 5,
                    ),
                    BoxShadow(
                      color: PigeonColors.accentPink(context)
                          .withValues(alpha: 0.2),
                      blurRadius: 80,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/pigeon_icon_hq.png',
                    fit: BoxFit.cover,
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, curve: Curves.easeOut)
                  .scale(
                    begin: const Offset(0.75, 0.75),
                    end: const Offset(1.0, 1.0),
                    duration: 600.ms,
                    curve: Curves.easeOutCubic,
                  ),

              const SizedBox(height: 28),

              // Brand name with gradient
              ShaderMask(
                shaderCallback: (bounds) =>
                    PigeonColors.primaryGradient(context)
                        .createShader(bounds),
                child: Text(
                  'PIGEON',
                  style: GoogleFonts.outfit(
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 4,
                  ),
                ),
              )
                  .animate(delay: 200.ms)
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: 0.3, end: 0, duration: 500.ms),

              const SizedBox(height: 10),

              // Tagline
              Text(
                'The smartest messenger ever built.',
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: PigeonColors.textSecondary(context),
                ),
              ).animate(delay: 500.ms).fadeIn(duration: 400.ms),
            ],
          ),
        ),
      ),
    );
  }
}
