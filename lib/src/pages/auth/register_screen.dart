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

/// PIGEON Registration Screen (Theme-Aware)
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final authService = ref.read(firebaseAuthProvider);
      await authService.createUserWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (mounted) context.go('/onboarding');
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String msg = 'An error occurred during registration.';
        if (e.code == 'email-already-in-use') {
          msg = 'Email is already registered. Try logging in.';
        } else if (e.code == 'weak-password') {
          msg = 'Password is too weak.';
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isGoogleLoading = true);
    try {
      final authService = ref.read(firebaseAuthProvider);
      final result = await authService.signInWithGoogle();
      if (result == null) {
        if (mounted) setState(() => _isGoogleLoading = false);
        return;
      }

      if (mounted) {
        final userService = ref.read(userServiceProvider);
        final pigeonUser = await userService.getUser(result.user!.uid);
        if (!mounted) return;
        if (pigeonUser == null) {
          context.go('/onboarding');
        } else {
          context.go('/home');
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
          SnackBar(content: Text('Google Sign In Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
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
            center: const Alignment(0.5, -0.3),
            radius: 1.5,
            colors: [
              PigeonColors.violet(context).withValues(alpha: dark ? 0.06 : 0.10),
              PigeonColors.primaryBlue(context).withValues(alpha: dark ? 0.04 : 0.06),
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
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: PigeonColors.primaryBlue(context).withValues(alpha: 0.25),
                          blurRadius: 25,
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

                  const Gap(16),

                  // Header
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        PigeonColors.primaryGradient(context).createShader(bounds),
                    child: Text(
                      'Create Account',
                      style: GoogleFonts.outfit(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ).animate().fadeIn(duration: 300.ms),

                  const Gap(8),

                  Text(
                    'Join PIGEON — the smartest messenger',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: PigeonColors.textSecondary(context),
                    ),
                  ).animate(delay: 100.ms).fadeIn(duration: 300.ms),

                  const Gap(32),

                  // Form
                  GlassCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GlassInputField(
                          controller: _emailController,
                          hintText: 'Email address',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          prefixIcon: Icon(Icons.email_outlined,
                              color: PigeonColors.textTertiary(context), size: 20),
                        ),
                        const Gap(20),
                        GlassInputField(
                          controller: _passwordController,
                          hintText: 'Password',
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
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
                        const Gap(20),
                        GlassInputField(
                          controller: _confirmPasswordController,
                          hintText: 'Confirm Password',
                          obscureText: _obscureConfirm,
                          textInputAction: TextInputAction.done,
                          prefixIcon: Icon(Icons.lock_outline_rounded,
                              color: PigeonColors.textTertiary(context), size: 20),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: PigeonColors.textTertiary(context),
                              size: 20,
                            ),
                            onPressed: () =>
                                setState(() => _obscureConfirm = !_obscureConfirm),
                          ),
                        ),
                        const Gap(24),
                        _buildPrimaryButton(
                          context: context,
                          label: _isLoading ? 'Creating...' : 'Create Account',
                          onTap: _isLoading ? () {} : _register,
                        ),
                      ],
                    ),
                  ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(
                        begin: 0.1,
                        end: 0,
                        duration: 400.ms,
                        curve: Curves.easeOutCubic,
                      ),

                  const Gap(24),

                  // Divider
                  Row(
                    children: [
                      Expanded(child: Divider(color: PigeonColors.glassBorder(context))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'OR',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: PigeonColors.textTertiary(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: PigeonColors.glassBorder(context))),
                    ],
                  ),

                  const Gap(24),

                  // Google Sign In
                  GestureDetector(
                    onTap: _isGoogleLoading ? null : _signInWithGoogle,
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isGoogleLoading)
                            SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: PigeonColors.primaryBlue(context),
                              ),
                            )
                          else
                            const _GoogleLogo(size: 22),
                          const Gap(10),
                          Text(
                            _isGoogleLoading ? 'Connecting...' : 'Continue with Google',
                            style: GoogleFonts.dmSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: PigeonColors.textPrimary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate(delay: 300.ms).fadeIn(duration: 300.ms),

                  const Gap(28),

                  // Login link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          color: PigeonColors.textSecondary(context),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: ShaderMask(
                          shaderCallback: (bounds) =>
                              PigeonColors.primaryGradient(context).createShader(bounds),
                          child: Text(
                            'Sign In',
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ).animate(delay: 400.ms).fadeIn(duration: 300.ms),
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

    final bluePaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final greenPaint = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final yellowPaint = Paint()
      ..color = const Color(0xFFFBBC05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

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
