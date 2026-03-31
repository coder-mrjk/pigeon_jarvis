import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_input_field.dart';

/// PIGEON Forgot Password Screen (Theme-Aware)
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.6),
            radius: 1.2,
            colors: [
              PigeonColors.primaryBlue(context).withValues(alpha: dark ? 0.06 : 0.10),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  // Back button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => context.pop(),
                      icon: Icon(Icons.arrow_back_rounded,
                          color: PigeonColors.textPrimary(context)),
                    ),
                  ),

                  const Gap(20),

                  // Icon
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12),
                      border: Border.all(
                        color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Icon(
                      _sent ? Icons.check_rounded : Icons.lock_reset_rounded,
                      size: 36,
                      color: PigeonColors.primaryBlue(context),
                    ),
                  ).animate().fadeIn(duration: 300.ms).scale(
                        begin: const Offset(0.8, 0.8),
                        duration: 400.ms,
                        curve: Curves.easeOutCubic,
                      ),

                  const Gap(24),

                  Text(
                    _sent ? 'Check your email' : 'Reset Password',
                    style: GoogleFonts.outfit(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: PigeonColors.textPrimary(context),
                    ),
                  ),

                  const Gap(8),

                  Text(
                    _sent
                        ? 'We\'ve sent a password reset link to your email.'
                        : 'Enter your email and we\'ll send you a reset link.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: PigeonColors.textSecondary(context),
                    ),
                  ),

                  const Gap(32),

                  if (!_sent)
                    GlassCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          GlassInputField(
                            controller: _emailController,
                            hintText: 'Email address',
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: Icon(Icons.email_outlined,
                                color: PigeonColors.textTertiary(context), size: 20),
                          ),
                          const Gap(24),
                          GestureDetector(
                            onTap: () {
                              setState(() => _sent = true);
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                gradient: PigeonColors.primaryGradient(context),
                                borderRadius: BorderRadius.circular(
                                    PigeonSpacing.radiusMd),
                                boxShadow: [
                                  BoxShadow(
                                    color: PigeonColors.primaryBlue(context)
                                        .withValues(alpha: 0.35),
                                    blurRadius: 20,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  'Send Reset Link',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 400.ms).slideY(
                          begin: 0.1,
                          end: 0,
                          duration: 400.ms,
                          curve: Curves.easeOutCubic,
                        )
                  else
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
                        decoration: BoxDecoration(
                          color: PigeonColors.glassFill(context),
                          borderRadius:
                              BorderRadius.circular(PigeonSpacing.radiusMd),
                          border:
                              Border.all(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          'Back to Login',
                          style: GoogleFonts.dmSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: PigeonColors.primaryBlue(context),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(duration: 400.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
