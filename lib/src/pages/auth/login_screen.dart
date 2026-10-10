import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_input_field.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/user_service.dart';
import '../../services/kx_auth_service.dart';
import '../../state/auth_state.dart';

/// PIGEON Login Screen (Theme-Aware)
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  int _selectedAuthMethod = 0; // 0: KX Auth, 1: Google Auth
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your KX Mail / username and password')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      await KXAuthService.instance.signInWithKxAuth(
        identifier: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (mounted) context.go('/loading');
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String msg = 'An error occurred during sign in.';
        if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
          msg = 'Wrong KX Mail/Username or Password.';
        } else if (e.code == 'invalid-email') {
          msg = 'Invalid KX Mail address format.';
        } else {
          msg = e.message ?? msg;
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isGoogleLoading = true);
    try {
      final authService = ref.read(firebaseAuthProvider);
      final result = await authService.signInWithGoogle();
      if (result == null) {
        // User cancelled
        if (mounted) setState(() => _isGoogleLoading = false);
        return;
      }

      if (mounted) {
        // Check if user has a profile — if not, send to onboarding
        final userService = ref.read(userServiceProvider);
        final pigeonUser = await userService.getUser(result.user!.uid);
        if (!mounted) return;
        if (pigeonUser == null) {
          context.go('/onboarding');
        } else {
          context.go('/loading');
        }
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String msg = 'An error occurred during sign in.';
        if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
          msg = 'Wrong Email or Password.';
        } else if (e.code == 'invalid-email') {
          msg = 'Invalid Email address format.';
        } else {
          msg = e.message ?? msg;
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // If the auth state changes to authenticated while on login screen, route to loading
    ref.listen<AuthStatus>(authProvider, (previous, next) {
      if (next == AuthStatus.authenticated && mounted) {
        context.go('/loading');
      } else if (next == AuthStatus.needsOnboarding && mounted) {
        context.go('/onboarding');
      }
    });

    final dark = PigeonColors.isDark(context);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.3, -0.5),
            radius: 1.5,
            colors: [
              PigeonColors.primaryBlue(context).withValues(alpha: dark ? 0.08 : 0.12),
              PigeonColors.accentPink(context).withValues(alpha: dark ? 0.04 : 0.06),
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
                  // Logo
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: PigeonColors.primaryBlue(context).withValues(alpha: 0.30),
                          blurRadius: 30,
                        ),
                        BoxShadow(
                          color: PigeonColors.accentPink(context).withValues(alpha: 0.15),
                          blurRadius: 50,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/pigeon_icon_hq.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ).animate().fadeIn(duration: 400.ms).scale(
                        begin: const Offset(0.8, 0.8),
                        duration: 500.ms,
                        curve: Curves.easeOutCubic,
                      ),

                  const Gap(20),

                  // Header
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        PigeonColors.primaryGradient(context).createShader(bounds),
                    child: Text(
                      'Welcome Back',
                      style: GoogleFonts.outfit(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ).animate().fadeIn(duration: 300.ms),

                  const Gap(8),

                  Text(
                    'Sign in to continue to PIGEON',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: PigeonColors.textSecondary(context),
                    ),
                  ).animate(delay: 100.ms).fadeIn(duration: 300.ms),

                  const Gap(8),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: PigeonColors.primaryBlue(context).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: PigeonColors.primaryBlue(context).withValues(alpha: 0.25),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shield_rounded, size: 12, color: PigeonColors.primaryBlue(context)),
                        const Gap(5),
                        Text(
                          'Powered by KX Auth™ • Karthix Labs',
                          style: GoogleFonts.dmMono(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: PigeonColors.primaryBlue(context),
                          ),
                        ),
                      ],
                    ),
                  ).animate(delay: 150.ms).fadeIn(duration: 300.ms),

                  const Gap(20),

                  // ─── Dual-Method Auth Switcher (KX Auth vs Google Auth) ───
                  Container(
                    height: 48,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color(0xFF131D33).withValues(alpha: 0.6)
                          : Colors.black.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: dark ? Colors.white12 : Colors.black12,
                      ),
                    ),
                    child: Row(
                      children: [
                        // KX Auth Tab
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedAuthMethod = 0),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              decoration: BoxDecoration(
                                gradient: _selectedAuthMethod == 0
                                    ? const LinearGradient(
                                        colors: [Color(0xFF00E5FF), Color(0xFF8B5CF6)],
                                      )
                                    : null,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.verified_user_rounded,
                                      size: 14,
                                      color: _selectedAuthMethod == 0
                                          ? Colors.black
                                          : (dark ? Colors.white70 : Colors.black87),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'KX AUTH™',
                                      style: GoogleFonts.orbitron(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.0,
                                        color: _selectedAuthMethod == 0
                                            ? Colors.black
                                            : (dark ? Colors.white70 : Colors.black87),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Google Auth Tab
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedAuthMethod = 1),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              decoration: BoxDecoration(
                                color: _selectedAuthMethod == 1
                                    ? (dark ? Colors.white.withValues(alpha: 0.15) : Colors.white)
                                    : null,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: _selectedAuthMethod == 1
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.1),
                                          blurRadius: 8,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const _GoogleLogo(size: 14),
                                    const SizedBox(width: 6),
                                    Text(
                                      'GOOGLE AUTH',
                                      style: GoogleFonts.dmSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: dark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 300.ms),

                  const Gap(20),

                  // ─── Method 1: KX Auth Panel ───
                  if (_selectedAuthMethod == 0)
                    GlassCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF00E5FF),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'KARTHIX LABS IDENTITY SIGN-IN',
                                style: GoogleFonts.orbitron(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                  color: const Color(0xFF00E5FF),
                                ),
                              ),
                            ],
                          ),
                          const Gap(16),
                          GlassInputField(
                            controller: _emailController,
                            hintText: 'KX Mail or Username (e.g. karthick@kxlabs.id)',
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            prefixIcon: Icon(Icons.alternate_email_rounded,
                                color: const Color(0xFF00E5FF), size: 20),
                          ),
                          const Gap(16),
                          GlassInputField(
                            controller: _passwordController,
                            hintText: 'Password',
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            prefixIcon: Icon(Icons.lock_outline_rounded,
                                color: PigeonColors.textTertiary(context), size: 20),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: PigeonColors.textTertiary(context),
                                size: 20,
                              ),
                              onPressed: () =>
                                  setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          const Gap(14),
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: () => context.push('/forgot-password'),
                              child: Text(
                                'Forgot Password?',
                                style: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF00E5FF),
                                ),
                              ),
                            ),
                          ),
                          const Gap(22),
                          _buildPrimaryButton(
                            context: context,
                            label: _isLoading ? 'Authenticating KX...' : 'Sign In with KX Auth',
                            onTap: _isLoading ? () {} : _login,
                          ),
                          const Gap(18),
                          // Dedicated Create KX Account Button
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: const Color(0xFF00E5FF).withValues(alpha: 0.45),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () => context.push('/kx-register'),
                            icon: const Icon(
                              Icons.person_add_alt_1_rounded,
                              size: 18,
                              color: Color(0xFF00E5FF),
                            ),
                            label: Text(
                              'Create KX Account (@kxlabs.id)',
                              style: GoogleFonts.orbitron(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                                color: const Color(0xFF00E5FF),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 300.ms)
                  else
                    // ─── Method 2: Google Auth Panel ───
                    GlassCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const _GoogleLogo(size: 18),
                              const SizedBox(width: 8),
                              Text(
                                'GOOGLE 1-TAP AUTHENTICATION',
                                style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                  color: PigeonColors.textPrimary(context),
                                ),
                              ),
                            ],
                          ),
                          const Gap(10),
                          Text(
                            'Sign in instantly with your verified Google account. Your profile and contacts will be linked seamlessly.',
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              color: PigeonColors.textSecondary(context),
                              height: 1.4,
                            ),
                          ),
                          const Gap(24),
                          GestureDetector(
                            onTap: _isGoogleLoading ? null : _signInWithGoogle,
                            child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                color: dark
                                    ? Colors.white.withValues(alpha: 0.12)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: dark
                                      ? Colors.white.withValues(alpha: 0.25)
                                      : Colors.black12,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (_isGoogleLoading)
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: PigeonColors.primaryBlue(context),
                                      ),
                                    )
                                  else
                                    const _GoogleLogo(size: 22),
                                  const Gap(12),
                                  Text(
                                    _isGoogleLoading ? 'Connecting Google...' : 'Continue with Google',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: dark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Gap(18),
                          Center(
                            child: TextButton(
                              onPressed: () => context.push('/register'),
                              child: Text(
                                'Standard Email / Password Setup →',
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  color: PigeonColors.textSecondary(context),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 300.ms),

                  const Gap(20),

                  // Legal links
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => context.push('/privacy-policy'),
                        child: Text(
                          'Privacy Policy',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: PigeonColors.textTertiary(context),
                            decoration: TextDecoration.underline,
                            decorationColor: PigeonColors.textTertiary(context),
                          ),
                        ),
                      ),
                      Text(' • ',
                        style: TextStyle(color: PigeonColors.textTertiary(context), fontSize: 12),
                      ),
                      GestureDetector(
                        onTap: () => context.push('/terms-of-service'),
                        child: Text(
                          'Terms of Service',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: PigeonColors.textTertiary(context),
                            decoration: TextDecoration.underline,
                            decorationColor: PigeonColors.textTertiary(context),
                          ),
                        ),
                      ),
                    ],
                  ).animate(delay: 500.ms).fadeIn(duration: 300.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required BuildContext context,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: PigeonColors.primaryGradient(context),
          borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
          boxShadow: [
            BoxShadow(
              color: PigeonColors.primaryBlue(context).withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: PigeonColors.accentPink(context).withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

/// Official Google "G" logo drawn with CustomPainter — no asset needed
class _GoogleLogo extends StatelessWidget {
  final double size;
  const _GoogleLogo({this.size = 24});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width;
    final center = Offset(s / 2, s / 2);
    final radius = s / 2;
    final strokeWidth = s * 0.18;

    // Blue arc (top-right) — 0° to -90° (12 o'clock to 3 o'clock)
    final bluePaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Green arc (bottom-right) — 90° to 0°
    final greenPaint = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Yellow arc (bottom-left) — 180° to 90°
    final yellowPaint = Paint()
      ..color = const Color(0xFFFBBC05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Red arc (top-left) — 270° to 180°
    final redPaint = Paint()
      ..color = const Color(0xFFEA4335)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    // Start angle 0 is at 3 o'clock. Angles grow clockwise (+ is down, - is up).
    // Pi/2 (1.57) is 6 o'clock. Pi (3.14) is 9 o'clock. 3Pi/2 (4.71) is 12 o'clock.

    // Red arc (Top left -> Top right)
    canvas.drawArc(rect, 3.14159, 1.8, false, redPaint);

    // Yellow arc (Bottom left -> Middle left)
    canvas.drawArc(rect, 2.5, 0.64159, false, yellowPaint);

    // Green arc (Bottom right -> Bottom left)
    canvas.drawArc(rect, 0.8, 1.7, false, greenPaint);

    // Blue arc (Middle right -> Bottom right)
    canvas.drawArc(rect, 0.0, 0.8, false, bluePaint);

    // Blue horizontal bar (the dash in the "G")
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTRB(s * 0.5, s * 0.42, s, s * 0.58),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
