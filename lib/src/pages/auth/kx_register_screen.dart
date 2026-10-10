import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import '../../services/kx_auth_service.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_input_field.dart';

/// 🏛️ PIGEON™ — Karthix Labs (KX Labs) Universal Registration Portal
/// Branded: KX Auth™ Registration
/// Creates a unified @kxlabs.id citizen profile with instant profile auto-extraction.
class KXRegisterScreen extends StatefulWidget {
  const KXRegisterScreen({super.key});

  @override
  State<KXRegisterScreen> createState() => _KXRegisterScreenState();
}

class _KXRegisterScreenState extends State<KXRegisterScreen> {
  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  DateTime? _selectedDob;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String _previewKxMail = 'username@kxlabs.id';
  String _selectedAvatarInitial = 'K';

  @override
  void initState() {
    super.initState();
    _usernameController.addListener(_onUsernameChanged);
    _fullNameController.addListener(_onFullNameChanged);
  }

  void _onUsernameChanged() {
    final clean = KXAuthService.cleanUsername(_usernameController.text);
    setState(() {
      _previewKxMail = clean.isEmpty ? 'username@kxlabs.id' : '$clean@kxlabs.id';
    });
  }

  void _onFullNameChanged() {
    final text = _fullNameController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _selectedAvatarInitial = text[0].toUpperCase();
      });
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final initialDate = DateTime(2002, 1, 1);
    final firstDate = DateTime(1940);
    final lastDate = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF00E5FF),
              onPrimary: Colors.black,
              surface: Color(0xFF0F172A),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDob = picked);
    }
  }

  Future<void> _handleRegister() async {
    final fullName = _fullNameController.text.trim();
    final username = KXAuthService.cleanUsername(_usernameController.text);
    final bio = _bioController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (fullName.isEmpty || username.isEmpty || password.isEmpty) {
      _showToast('Please fill in all mandatory fields');
      return;
    }

    if (username.length < 3) {
      _showToast('Username must be at least 3 characters');
      return;
    }

    if (_selectedDob == null) {
      _showToast('Please select your Date of Birth');
      return;
    }

    if (password.length < 6) {
      _showToast('Password must be at least 6 characters');
      return;
    }

    if (password != confirm) {
      _showToast('Passwords do not match');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final dobStr = '${_selectedDob!.year}-${_selectedDob!.month.toString().padLeft(2, '0')}-${_selectedDob!.day.toString().padLeft(2, '0')}';

      await KXAuthService.instance.registerKxAccount(
        fullName: fullName,
        rawUsername: username,
        dob: dobStr,
        bio: bio.isNotEmpty ? bio : 'Karthix Labs Universal Citizen',
        password: password,
        avatarValue: _selectedAvatarInitial,
      );

      if (mounted) {
        _showToast('✓ KX Account Created: $_previewKxMail', isSuccess: true);
        context.go('/loading');
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String msg = e.message ?? 'Registration failed';
        if (e.code == 'email-already-in-use') {
          msg = 'This KX Mail (@kxlabs.id) is already registered.';
        }
        _showToast(msg);
      }
    } catch (e) {
      if (mounted) {
        _showToast('Registration Error: $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showToast(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.dmSans(
            color: isSuccess ? const Color(0xFF00E5FF) : Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: isSuccess ? const Color(0xFF0F172A) : const Color(0xFFE11D48),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF060B18) : const Color(0xFFF1F5F9),
      body: Stack(
        children: [
          // Ambient Glow Background
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.15),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Back button & Title Row
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                        color: dark ? Colors.white : Colors.black87,
                      ),
                      const Spacer(),
                      // Karthix Labs Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E5FF).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF00E5FF).withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              size: 14,
                              color: Color(0xFF00E5FF),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'KARTHIX LABS',
                              style: GoogleFonts.orbitron(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5,
                                color: const Color(0xFF00E5FF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const Gap(16),

                  // Header Title
                  Text(
                    'KX Auth™ Portal',
                    style: GoogleFonts.outfit(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: dark ? Colors.white : const Color(0xFF0F172A),
                      letterSpacing: -0.5,
                    ),
                  ).animate().fadeIn().slideY(begin: 0.2, end: 0),

                  const Gap(6),

                  Text(
                    'Create your universal Karthix Labs identity (@kxlabs.id) for seamless multi-platform authentication.',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: dark ? Colors.white60 : Colors.black54,
                      height: 1.4,
                    ),
                  ).animate().fadeIn(delay: 100.ms),

                  const Gap(24),

                  // Live Generated Identity Preview Card
                  GlassCard(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        // Avatar Bubble
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF00E5FF), Color(0xFF8B5CF6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00E5FF).withValues(alpha: 0.35),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              _selectedAvatarInitial,
                              style: GoogleFonts.outfit(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'OFFICIAL KX MAIL IDENTITY',
                                style: GoogleFonts.orbitron(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                  color: const Color(0xFF00E5FF),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _previewKxMail,
                                style: GoogleFonts.firaCode(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: dark ? Colors.white : const Color(0xFF0F172A),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Auto-synced across PIGEON & KX Apps',
                                style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  color: dark ? Colors.white38 : Colors.black38,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 200.ms),

                  const Gap(24),

                  // Personal Information Section
                  _buildSectionHeader('1. PERSONAL DETAILS', dark),
                  const Gap(10),

                  GlassInputField(
                    controller: _fullNameController,
                    hintText: 'Full Name (e.g. Jaikarthick T. S.)',
                    prefixIcon: Icon(Icons.badge_rounded, color: const Color(0xFF00E5FF), size: 20),
                  ),

                  const Gap(12),

                  // Date of Birth Picker Field
                  InkWell(
                    onTap: _pickDob,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: dark ? const Color(0xFF131D33).withValues(alpha: 0.6) : Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: dark ? Colors.white12 : Colors.black12,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.cake_rounded,
                            size: 20,
                            color: const Color(0xFF00E5FF),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _selectedDob != null
                                ? 'DOB: ${_selectedDob!.day}/${_selectedDob!.month}/${_selectedDob!.year}'
                                : 'Select Date of Birth (Required)',
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              color: _selectedDob != null
                                  ? (dark ? Colors.white : Colors.black87)
                                  : (dark ? Colors.white38 : Colors.black38),
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.calendar_month_rounded, size: 18, color: Colors.white38),
                        ],
                      ),
                    ),
                  ),

                  const Gap(20),

                  // Username & Bio Section
                  _buildSectionHeader('2. USERNAME & IDENTITY', dark),
                  const Gap(10),

                  GlassInputField(
                    controller: _usernameController,
                    hintText: 'Desired Username (e.g. karthick)',
                    prefixIcon: Icon(Icons.alternate_email_rounded, color: const Color(0xFF00E5FF), size: 20),
                  ),

                  const Gap(12),

                  GlassInputField(
                    controller: _bioController,
                    hintText: 'Bio / Status (e.g. Lead Systems Architect)',
                    prefixIcon: Icon(Icons.format_quote_rounded, color: const Color(0xFF8B5CF6), size: 20),
                  ),

                  const Gap(20),

                  // Password Section
                  _buildSectionHeader('3. SECURITY CREDENTIALS', dark),
                  const Gap(10),

                  GlassInputField(
                    controller: _passwordController,
                    hintText: 'Password (min. 6 characters)',
                    prefixIcon: Icon(Icons.lock_outline_rounded, color: Colors.white60, size: 20),
                    obscureText: _obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                        size: 20,
                        color: dark ? Colors.white38 : Colors.black38,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),

                  const Gap(12),

                  GlassInputField(
                    controller: _confirmPasswordController,
                    hintText: 'Confirm Password',
                    prefixIcon: Icon(Icons.lock_rounded, color: Colors.white60, size: 20),
                    obscureText: _obscurePassword,
                  ),

                  const Gap(28),

                  // Register Action Button
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF00E5FF), Color(0xFF8B5CF6)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E5FF).withValues(alpha: 0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _isLoading ? null : _handleRegister,
                            borderRadius: BorderRadius.circular(16),
                            child: Center(
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.black,
                                        strokeWidth: 2.2,
                                      ),
                                    )
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'CREATE KX ACCOUNT',
                                          style: GoogleFonts.orbitron(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.5,
                                            color: Colors.black,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 18,
                                          color: Colors.black,
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const Gap(20),

                  // Return to Login Link
                  Center(
                    child: TextButton(
                      onPressed: () => context.pop(),
                      child: RichText(
                        text: TextSpan(
                          text: 'Already have a KX ID? ',
                          style: GoogleFonts.dmSans(
                            color: dark ? Colors.white60 : Colors.black54,
                            fontSize: 13,
                          ),
                          children: [
                            TextSpan(
                              text: 'Sign In via KX Auth',
                              style: GoogleFonts.dmSans(
                                color: const Color(0xFF00E5FF),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const Gap(16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool dark) {
    return Text(
      title,
      style: GoogleFonts.orbitron(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: dark ? Colors.white38 : Colors.black45,
      ),
    );
  }
}
