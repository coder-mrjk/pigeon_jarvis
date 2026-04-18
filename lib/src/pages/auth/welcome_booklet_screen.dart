import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../theme/pigeon_colors.dart';

/// PIGEON™ — Welcome Booklet v2.0
/// Interactive, visually-rich onboarding experience.
/// © 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.
class WelcomeBookletScreen extends StatefulWidget {
  const WelcomeBookletScreen({super.key});

  @override
  State<WelcomeBookletScreen> createState() => _WelcomeBookletScreenState();
}

class _WelcomeBookletScreenState extends State<WelcomeBookletScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  static const _totalPages = 7;

  late AnimationController _pulseController;
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pulseController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  Future<void> _completeBooklet() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenWelcomeBooklet', true);
    if (mounted) context.go('/login');
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final size = MediaQuery.of(context).size;

    // Page-specific gradient colors
    final pageColors = [
      [PigeonColors.primaryBlue(context), PigeonColors.accentPink(context)],
      [PigeonColors.primaryBlue(context), PigeonColors.violet(context)],
      [PigeonColors.aiCyan(context), PigeonColors.primaryBlue(context)],
      [PigeonColors.green(context), PigeonColors.aiCyan(context)],
      [PigeonColors.amber(context), PigeonColors.primaryBlue(context)],
      [PigeonColors.accentPink(context), PigeonColors.violet(context)],
      [PigeonColors.primaryBlue(context), PigeonColors.accentPink(context)],
    ];

    final currentColors = pageColors[_currentPage];

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        decoration: BoxDecoration(
          color: PigeonColors.bgBase(context),
          gradient: RadialGradient(
            center: const Alignment(0.3, -0.6),
            radius: 1.8,
            colors: [
              currentColors[0].withValues(alpha: dark ? 0.08 : 0.12),
              currentColors[1].withValues(alpha: dark ? 0.04 : 0.06),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ─── Top Bar ────────────────
              _buildTopBar(context, currentColors[0]),
              // ─── Page Content ────────────────
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildPage1Welcome(context, size, dark),
                    _buildPage2Messaging(context, size, dark),
                    _buildPage3AI(context, size, dark),
                    _buildPage4Privacy(context, size, dark),
                    _buildPage5Ecosystem(context, size, dark),
                    _buildPage6Design(context, size, dark),
                    _buildPage7GetStarted(context, size, dark),
                  ],
                ),
              ),
              // ─── Bottom Navigation ────────────────
              _buildBottomNav(context, currentColors[0]),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // TOP BAR
  // ═══════════════════════════════════════════════════════════
  Widget _buildTopBar(BuildContext context, Color color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Row(
        children: [
          // Animated progress dots
          Row(
            children: List.generate(_totalPages, (i) {
              final isActive = i == _currentPage;
              final isPast = i < _currentPage;
              return GestureDetector(
                onTap: () => _goToPage(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: isActive ? 28 : 10,
                  height: 10,
                  margin: const EdgeInsets.only(right: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    gradient: isActive
                        ? LinearGradient(colors: [color, color.withValues(alpha: 0.6)])
                        : null,
                    color: isActive
                        ? null
                        : isPast
                            ? color.withValues(alpha: 0.4)
                            : PigeonColors.glassFill(context),
                    border: isActive || isPast
                        ? null
                        : Border.all(color: PigeonColors.glassBorder(context)),
                    boxShadow: isActive
                        ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8)]
                        : null,
                  ),
                ),
              );
            }),
          ),
          const Spacer(),
          if (_currentPage < _totalPages - 1)
            GestureDetector(
              onTap: _completeBooklet,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: PigeonColors.glassFill(context),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: PigeonColors.glassBorder(context)),
                ),
                child: Text('Skip', style: GoogleFonts.dmSans(
                  fontSize: 13, fontWeight: FontWeight.w600,
                  color: PigeonColors.textSecondary(context),
                )),
              ),
            ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // BOTTOM NAV
  // ═══════════════════════════════════════════════════════════
  Widget _buildBottomNav(BuildContext context, Color color) {
    final isLast = _currentPage == _totalPages - 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          // Back button
          if (_currentPage > 0)
            GestureDetector(
              onTap: () => _goToPage(_currentPage - 1),
              child: Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: PigeonColors.glassFill(context),
                  border: Border.all(color: PigeonColors.glassBorder(context)),
                ),
                child: Icon(Icons.arrow_back_rounded,
                    color: PigeonColors.textSecondary(context), size: 20),
              ),
            ),
          const Spacer(),
          // Page label
          Text(
            '${_currentPage + 1} of $_totalPages',
            style: GoogleFonts.dmMono(
              fontSize: 12, color: PigeonColors.textTertiary(context),
            ),
          ),
          const Spacer(),
          // Next / Get Started button
          GestureDetector(
            onTap: () {
              if (isLast) {
                _completeBooklet();
              } else {
                _goToPage(_currentPage + 1);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              height: 48,
              padding: EdgeInsets.symmetric(horizontal: isLast ? 28 : 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.7)]),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 4)),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isLast ? 'Get Started' : 'Next',
                    style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  const Gap(6),
                  Icon(isLast ? Icons.rocket_launch_rounded : Icons.arrow_forward_rounded,
                      color: Colors.white, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PAGE 1: WELCOME
  // ═══════════════════════════════════════════════════════════
  Widget _buildPage1Welcome(BuildContext context, Size size, bool dark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          Gap(size.height * 0.04),

          // Animated hero illustration
          AnimatedBuilder(
            animation: _floatController,
            builder: (context, child) {
              final offset = sin(_floatController.value * pi * 2) * 8;
              return Transform.translate(
                offset: Offset(0, offset),
                child: child,
              );
            },
            child: Container(
              width: 140, height: 140,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    PigeonColors.primaryBlue(context).withValues(alpha: 0.15),
                    PigeonColors.accentPink(context).withValues(alpha: 0.10),
                  ],
                ),
                border: Border.all(
                  color: PigeonColors.primaryBlue(context).withValues(alpha: 0.2),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: PigeonColors.primaryBlue(context).withValues(alpha: 0.25),
                    blurRadius: 50, spreadRadius: 5,
                  ),
                  BoxShadow(
                    color: PigeonColors.accentPink(context).withValues(alpha: 0.15),
                    blurRadius: 80, spreadRadius: 10,
                  ),
                ],
              ),
              child: Image.asset('assets/images/pigeon_icon_hq.png', fit: BoxFit.contain),
            ),
          ).animate().scale(duration: 700.ms, curve: Curves.elasticOut),

          const Gap(28),

          // Title with shimmer gradient
          ShaderMask(
            shaderCallback: (bounds) =>
                PigeonColors.primaryGradient(context).createShader(bounds),
            child: Text(
              'Welcome to\nPIGEON™',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 38, fontWeight: FontWeight.w800, height: 1.15, color: Colors.white,
              ),
            ),
          ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.08),

          const Gap(14),

          Text(
            'The world\'s most intelligent AI-powered\nprivate messaging platform',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 16, color: PigeonColors.textSecondary(context), height: 1.5,
            ),
          ).animate(delay: 300.ms).fadeIn(),

          const Gap(24),

          // Feature highlight cards in a 2x2 grid
          Row(
            children: [
              Expanded(child: _buildMiniCard(context, '💬', 'Real-Time\nMessaging',
                  PigeonColors.primaryBlue(context))),
              const Gap(10),
              Expanded(child: _buildMiniCard(context, '🤖', 'JARVIS\nAI Assistant',
                  PigeonColors.aiCyan(context))),
            ],
          ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.05),
          const Gap(10),
          Row(
            children: [
              Expanded(child: _buildMiniCard(context, '👥', 'Groups &\nCommunities',
                  PigeonColors.green(context))),
              const Gap(10),
              Expanded(child: _buildMiniCard(context, '🔒', 'Privacy\nFirst Design',
                  PigeonColors.violet(context))),
            ],
          ).animate(delay: 500.ms).fadeIn().slideY(begin: 0.05),

          const Gap(20),

          // Screenshot placeholder — user will add
          _buildScreenshotPlaceholder(context, 'screenshot_home',
            'Home Screen Preview', PigeonColors.primaryBlue(context)),

          const Gap(24),

          // Creator badge
          _buildCreatorBadge(context).animate(delay: 600.ms).fadeIn(),

          const Gap(40),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PAGE 2: MESSAGING
  // ═══════════════════════════════════════════════════════════
  Widget _buildPage2Messaging(BuildContext context, Size size, bool dark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          Gap(size.height * 0.03),

          _buildPageHeader(context, '💬', 'Messaging',
            'Send messages instantly with rich features',
            PigeonColors.primaryBlue(context)),

          const Gap(20),

          // Screenshot placeholder
          _buildScreenshotPlaceholder(context, 'screenshot_chat',
            'Chat Screen Preview', PigeonColors.primaryBlue(context)),

          const Gap(20),

          // Feature list with icons
          _buildFeatureRow(context, Icons.flash_on_rounded, 'Instant Delivery',
            'Messages arrive in real-time with zero delay', PigeonColors.amber(context), 0),
          const Gap(10),
          _buildFeatureRow(context, Icons.keyboard_rounded, 'Typing Indicators',
            'See when your friend is typing a response', PigeonColors.primaryBlue(context), 50),
          const Gap(10),
          _buildFeatureRow(context, Icons.done_all_rounded, 'Read Receipts',
            'Blue ticks show when your message is read', PigeonColors.aiCyan(context), 100),
          const Gap(10),
          _buildFeatureRow(context, Icons.emoji_emotions_rounded, 'Reactions & Emoji',
            'React to any message with emoji', PigeonColors.amber(context), 150),
          const Gap(10),
          _buildFeatureRow(context, Icons.push_pin_rounded, 'Pin Messages',
            'Pin up to 25 important messages per chat', PigeonColors.accentPink(context), 200),
          const Gap(10),
          _buildFeatureRow(context, Icons.edit_rounded, 'Edit & Delete',
            'Edit messages within 15 min or delete anytime', PigeonColors.violet(context), 250),
          const Gap(10),
          _buildFeatureRow(context, Icons.code_rounded, 'Rich Formatting',
            'Bold, italic, code blocks, and quoted text', PigeonColors.green(context), 300),

          const Gap(40),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PAGE 3: JARVIS AI
  // ═══════════════════════════════════════════════════════════
  Widget _buildPage3AI(BuildContext context, Size size, bool dark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          Gap(size.height * 0.03),

          _buildPageHeader(context, '🤖', 'JARVIS AI',
            'Your personal AI assistant — powered by YOUR keys',
            PigeonColors.aiCyan(context)),

          const Gap(20),

          // Screenshot placeholder
          _buildScreenshotPlaceholder(context, 'screenshot_ai',
            'AI Chat Preview', PigeonColors.aiCyan(context)),

          const Gap(20),

          // How it works — step cards
          Text('HOW IT WORKS', style: GoogleFonts.dmSans(
            fontSize: 11, fontWeight: FontWeight.w700,
            color: PigeonColors.textTertiary(context), letterSpacing: 1.5,
          )),
          const Gap(12),

          _buildStepCard(context, '1', 'Get a Free API Key',
            'Visit aistudio.google.com and get your free Gemini API key.',
            PigeonColors.primaryBlue(context), Icons.key_rounded, 0),
          const Gap(10),
          _buildStepCard(context, '2', 'Add to PIGEON',
            'Go to Settings → AI Keys and paste your key. It\'s AES-256 encrypted instantly.',
            PigeonColors.green(context), Icons.lock_rounded, 50),
          const Gap(10),
          _buildStepCard(context, '3', 'Start Chatting!',
            'Open JARVIS or type @JarvisAI in any chat. Choose from 8 persona modes.',
            PigeonColors.violet(context), Icons.auto_awesome_rounded, 100),

          const Gap(20),

          // Persona mode grid
          Text('8 PERSONA MODES', style: GoogleFonts.dmSans(
            fontSize: 11, fontWeight: FontWeight.w700,
            color: PigeonColors.textTertiary(context), letterSpacing: 1.5,
          )),
          const Gap(12),

          Wrap(
            spacing: 8, runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _buildPersonaChip(context, '💬', 'Casual', PigeonColors.primaryBlue(context)),
              _buildPersonaChip(context, '🏢', 'Professional', PigeonColors.violet(context)),
              _buildPersonaChip(context, '🎨', 'Creative', PigeonColors.accentPink(context)),
              _buildPersonaChip(context, '⚔️', 'Debate', PigeonColors.amber(context)),
              _buildPersonaChip(context, '📖', 'Storyteller', PigeonColors.green(context)),
              _buildPersonaChip(context, '📚', 'Study', PigeonColors.aiCyan(context)),
              _buildPersonaChip(context, '👶', 'ELI5', PigeonColors.accentPink(context)),
              _buildPersonaChip(context, '✍️', 'Writer', PigeonColors.violet(context)),
            ],
          ).animate(delay: 200.ms).fadeIn(),

          const Gap(16),

          // Privacy badge
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PigeonColors.green(context).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: PigeonColors.green(context).withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_user_rounded, size: 20, color: PigeonColors.green(context)),
                const Gap(10),
                Expanded(child: Text(
                  'Your API keys are AES-256 encrypted. PIGEON never reads your AI conversations.',
                  style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.green(context), height: 1.4),
                )),
              ],
            ),
          ).animate(delay: 300.ms).fadeIn(),

          const Gap(40),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PAGE 4: PRIVACY & SECURITY
  // ═══════════════════════════════════════════════════════════
  Widget _buildPage4Privacy(BuildContext context, Size size, bool dark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          Gap(size.height * 0.03),

          _buildPageHeader(context, '🔒', 'Privacy First',
            'Your data belongs to you — always',
            PigeonColors.green(context)),

          const Gap(24),

          // Privacy features
          _buildPrivacyCard(context, Icons.visibility_off_rounded,
            'No Message Mining', 'We never scan, read, or mine your messages.', 0),
          const Gap(10),
          _buildPrivacyCard(context, Icons.key_rounded,
            'Your Keys, Your Data', 'AI keys are AES-256 encrypted. Only decrypted per-request.', 50),
          const Gap(10),
          _buildPrivacyCard(context, Icons.toggle_on_rounded,
            'Full Control', 'Toggle last seen, online status, and read receipts.', 100),
          const Gap(10),
          _buildPrivacyCard(context, Icons.block_rounded,
            'Block & Report', 'Block anyone instantly. Report inappropriate content.', 150),
          const Gap(10),
          _buildPrivacyCard(context, Icons.devices_rounded,
            'Session Control', 'See all devices. Remotely log out any session.', 200),
          const Gap(10),
          _buildPrivacyCard(context, Icons.delete_forever_rounded,
            'Delete Your Data', 'Delete your account and all data at any time.', 250),

          const Gap(24),

          // Legal links
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: PigeonColors.glassFill(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PigeonColors.glassBorder(context)),
            ),
            child: Column(
              children: [
                Text('Legal Documents', style: GoogleFonts.outfit(
                  fontSize: 15, fontWeight: FontWeight.w700,
                  color: PigeonColors.textPrimary(context),
                )),
                const Gap(14),
                _buildLegalButton(context, Icons.privacy_tip_rounded, 'Privacy Policy',
                  '/privacy-policy', PigeonColors.green(context)),
                const Gap(8),
                _buildLegalButton(context, Icons.description_rounded, 'Terms of Service',
                  '/terms-of-service', PigeonColors.primaryBlue(context)),
              ],
            ),
          ).animate(delay: 300.ms).fadeIn(),

          const Gap(40),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PAGE 5: ECOSYSTEM
  // ═══════════════════════════════════════════════════════════
  Widget _buildPage5Ecosystem(BuildContext context, Size size, bool dark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          Gap(size.height * 0.03),

          _buildPageHeader(context, '🔗', 'Instant Sync',
            'Cross-device ecosystem without QR scanning',
            PigeonColors.amber(context)),

          const Gap(24),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: PigeonColors.amber(context).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PigeonColors.amber(context).withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.qr_code_scanner_rounded, color: PigeonColors.amber(context), size: 30),
                const Gap(16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('No QR Code Required', style: GoogleFonts.outfit(
                        fontSize: 16, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context)
                      )),
                      const Gap(4),
                      Text('Unlike WhatsApp, PIGEON doesn\'t rely on your phone. Just login with your account on any device!',
                        style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textSecondary(context), height: 1.4)
                      )
                    ],
                  )
                )
              ],
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05),

          const Gap(20),

          Text('AVAILABLE ON', style: GoogleFonts.dmSans(
            fontSize: 11, fontWeight: FontWeight.w700,
            color: PigeonColors.textTertiary(context), letterSpacing: 1.5,
          )),
          const Gap(14),

          // Platform grid
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.0,
            children: [
              _buildMiniCard(context, '📱', 'Android', PigeonColors.green(context)),
              _buildMiniCard(context, '🍏', 'iOS', PigeonColors.textPrimary(context)),
              _buildMiniCard(context, '🌐', 'Web', PigeonColors.aiCyan(context)),
              _buildMiniCard(context, '🪟', 'Windows', PigeonColors.primaryBlue(context)),
              _buildMiniCard(context, '💻', 'macOS', PigeonColors.violet(context)),
              _buildMiniCard(context, '🐧', 'Linux', PigeonColors.amber(context)),
            ],
          ).animate(delay: 200.ms).fadeIn(),

          const Gap(40),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PAGE 6: DESIGN & THEMES
  // ═══════════════════════════════════════════════════════════
  Widget _buildPage6Design(BuildContext context, Size size, bool dark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          Gap(size.height * 0.03),

          _buildPageHeader(context, '🎨', 'Beautiful Design',
            'Crafted with the PIGEON Glass Design System',
            PigeonColors.accentPink(context)),

          const Gap(20),

          // Theme cards
          Row(
            children: [
              Expanded(child: _buildThemePreview(context, '☀️', 'Light',
                const Color(0xFFF8FAFF), Colors.black87)),
              const Gap(10),
              Expanded(child: _buildThemePreview(context, '🌙', 'Dark',
                const Color(0xFF0D1117), Colors.white)),
              const Gap(10),
              Expanded(child: _buildThemePreview(context, '⚫', 'AMOLED',
                const Color(0xFF000000), Colors.white)),
            ],
          ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.05),

          const Gap(20),

          // Color palette
          Text('COLOR PALETTE', style: GoogleFonts.dmSans(
            fontSize: 11, fontWeight: FontWeight.w700,
            color: PigeonColors.textTertiary(context), letterSpacing: 1.5,
          )),
          const Gap(14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildColorCircle(const Color(0xFF5B9CF5), 'Blue'),
              _buildColorCircle(const Color(0xFFF48FB1), 'Rose'),
              _buildColorCircle(const Color(0xFF9D4EFF), 'Violet'),
              _buildColorCircle(const Color(0xFF4DD0E1), 'Cyan'),
              _buildColorCircle(const Color(0xFF66BB6A), 'Green'),
              _buildColorCircle(const Color(0xFFFFB74D), 'Amber'),
            ],
          ).animate(delay: 200.ms).fadeIn(),

          const Gap(20),

          // Design features
          _buildFeatureRow(context, Icons.blur_on_rounded, 'Glassmorphism',
            'Frosted glass cards with translucent blur effects', PigeonColors.primaryBlue(context), 100),
          const Gap(10),
          _buildFeatureRow(context, Icons.animation_rounded, 'Spring Animations',
            'Smooth, physics-based transitions everywhere', PigeonColors.violet(context), 150),
          const Gap(10),
          _buildFeatureRow(context, Icons.gradient_rounded, 'Gradient System',
            'Blue-to-pink gradients across all screens', PigeonColors.accentPink(context), 200),
          const Gap(10),
          _buildFeatureRow(context, Icons.text_fields_rounded, 'Premium Typography',
            'Outfit + DM Sans from Google Fonts', PigeonColors.green(context), 250),

          const Gap(20),

          // Screenshot placeholder
          _buildScreenshotPlaceholder(context, 'screenshot_profile',
            'Profile Screen Preview', PigeonColors.accentPink(context)),

          const Gap(40),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PAGE 7: GET STARTED
  // ═══════════════════════════════════════════════════════════
  Widget _buildPage7GetStarted(BuildContext context, Size size, bool dark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          Gap(size.height * 0.06),

          // Big animated logo
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              final scale = 1.0 + (_pulseController.value * 0.05);
              return Transform.scale(scale: scale, child: child);
            },
            child: Container(
              width: 110, height: 110,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: PigeonColors.primaryGradient(context),
                boxShadow: [
                  BoxShadow(
                    color: PigeonColors.primaryBlue(context).withValues(alpha: 0.5),
                    blurRadius: 50, spreadRadius: 5,
                  ),
                ],
              ),
              child: Image.asset('assets/images/pigeon_icon_hq.png', fit: BoxFit.contain),
            ),
          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

          const Gap(28),

          Text('Ready to Fly? 🕊️', style: GoogleFonts.outfit(
            fontSize: 32, fontWeight: FontWeight.w800,
            color: PigeonColors.textPrimary(context),
          )).animate(delay: 200.ms).fadeIn().slideY(begin: 0.05),

          const Gap(12),

          Text(
            'Set up your account in 30 seconds.\nSign in with Google or Email.',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 15, color: PigeonColors.textSecondary(context), height: 1.5,
            ),
          ).animate(delay: 300.ms).fadeIn(),

          const Gap(32),

          // Setup steps
          _buildSetupStep(context, '1', 'Sign in', 'Google or Email — one tap',
            Icons.login_rounded, PigeonColors.primaryBlue(context), 100),
          const Gap(10),
          _buildSetupStep(context, '2', 'Your Identity', 'Pick name, @username & avatar',
            Icons.face_rounded, PigeonColors.accentPink(context), 150),
          const Gap(10),
          _buildSetupStep(context, '3', 'Start Chatting', 'Message friends & explore JARVIS AI',
            Icons.chat_rounded, PigeonColors.green(context), 200),

          const Gap(28),

          // Legal agreement
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: PigeonColors.glassFill(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PigeonColors.glassBorder(context)),
            ),
            child: Column(
              children: [
                Text('By continuing, you agree to our',
                  style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context)),
                ),
                const Gap(8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () => context.push('/privacy-policy'),
                      child: Text('Privacy Policy', style: GoogleFonts.dmSans(
                        fontSize: 13, fontWeight: FontWeight.w600,
                        color: PigeonColors.primaryBlue(context),
                        decoration: TextDecoration.underline,
                        decorationColor: PigeonColors.primaryBlue(context),
                      )),
                    ),
                    Text(' • ', style: TextStyle(color: PigeonColors.textTertiary(context))),
                    GestureDetector(
                      onTap: () => context.push('/terms-of-service'),
                      child: Text('Terms of Service', style: GoogleFonts.dmSans(
                        fontSize: 13, fontWeight: FontWeight.w600,
                        color: PigeonColors.primaryBlue(context),
                        decoration: TextDecoration.underline,
                        decorationColor: PigeonColors.primaryBlue(context),
                      )),
                    ),
                  ],
                ),
              ],
            ),
          ).animate(delay: 300.ms).fadeIn(),

          const Gap(60),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // SHARED WIDGETS
  // ═══════════════════════════════════════════════════════════

  Widget _buildPageHeader(BuildContext context, String emoji, String title,
      String subtitle, Color color) {
    return Column(
      children: [
        Container(
          width: 72, height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.12),
            border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 30)],
          ),
          child: Center(child: Text(emoji, style: const TextStyle(fontSize: 32))),
        ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
        const Gap(18),
        Text(title, style: GoogleFonts.outfit(
          fontSize: 30, fontWeight: FontWeight.w800,
          color: PigeonColors.textPrimary(context),
        )).animate(delay: 100.ms).fadeIn().slideY(begin: 0.05),
        const Gap(8),
        Text(subtitle, textAlign: TextAlign.center, style: GoogleFonts.dmSans(
          fontSize: 15, color: PigeonColors.textSecondary(context),
        )).animate(delay: 150.ms).fadeIn(),
      ],
    );
  }

  Widget _buildMiniCard(BuildContext context, String emoji, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 26)),
          const Gap(4),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, textAlign: TextAlign.center, style: GoogleFonts.dmSans(
                fontSize: 13, fontWeight: FontWeight.w600,
                color: PigeonColors.textPrimary(context), height: 1.2,
              )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScreenshotPlaceholder(BuildContext context, String assetName,
      String label, Color color) {
    final dark = PigeonColors.isDark(context);
    final borderColor = dark ? color.withValues(alpha: 0.7) : color.withValues(alpha: 0.9);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 220),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset(
          'assets/images/$assetName.png',
          fit: BoxFit.contain, // This guarantees the full image is visible without cropping
          errorBuilder: (context, error, stack) {
            // Fallback content if the asset fails to load
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 80),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.image_rounded, size: 40, color: color.withValues(alpha: 0.3)),
                  const Gap(8),
                  Text(label, style: GoogleFonts.dmSans(
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: color.withValues(alpha: 0.5),
                  )),
                ],
              ),
            );
          },
        ),
      ),
    ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.05).scale(begin: const Offset(0.95, 0.95));
  }

  Widget _buildFeatureRow(BuildContext context, IconData icon, String title,
      String desc, Color color, int delayMs) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PigeonColors.glassFill(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PigeonColors.glassBorder(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: color.withValues(alpha: 0.25)),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.outfit(
                  fontSize: 14, fontWeight: FontWeight.w600,
                  color: PigeonColors.textPrimary(context),
                )),
                const Gap(2),
                Text(desc, style: GoogleFonts.dmSans(
                  fontSize: 12, color: PigeonColors.textSecondary(context),
                )),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: Duration(milliseconds: delayMs)).fadeIn().slideX(begin: 0.04);
  }

  Widget _buildStepCard(BuildContext context, String num, String title,
      String desc, Color color, IconData icon, int delayMs) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.08), color.withValues(alpha: 0.02)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.7)]),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 12)],
            ),
            child: Center(child: Text(num, style: GoogleFonts.outfit(
              fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white,
            ))),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 16, color: color),
                    const Gap(6),
                    Text(title, style: GoogleFonts.outfit(
                      fontSize: 15, fontWeight: FontWeight.w700,
                      color: PigeonColors.textPrimary(context),
                    )),
                  ],
                ),
                const Gap(4),
                Text(desc, style: GoogleFonts.dmSans(
                  fontSize: 13, color: PigeonColors.textSecondary(context), height: 1.4,
                )),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: Duration(milliseconds: delayMs)).fadeIn().slideY(begin: 0.05);
  }

  Widget _buildPersonaChip(BuildContext context, String emoji, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const Gap(6),
          Text(label, style: GoogleFonts.dmSans(
            fontSize: 12, fontWeight: FontWeight.w600, color: color,
          )),
        ],
      ),
    );
  }

  Widget _buildPrivacyCard(BuildContext context, IconData icon, String title,
      String desc, int delayMs) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PigeonColors.green(context).withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PigeonColors.green(context).withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: PigeonColors.green(context).withValues(alpha: 0.12),
            ),
            child: Icon(icon, size: 20, color: PigeonColors.green(context)),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.outfit(
                  fontSize: 14, fontWeight: FontWeight.w600,
                  color: PigeonColors.textPrimary(context),
                )),
                const Gap(2),
                Text(desc, style: GoogleFonts.dmSans(
                  fontSize: 12, color: PigeonColors.textSecondary(context),
                )),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: Duration(milliseconds: delayMs)).fadeIn().slideX(begin: 0.04);
  }

  Widget _buildLegalButton(BuildContext context, IconData icon, String title,
      String route, Color color) {
    return GestureDetector(
      onTap: () => context.push(route),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const Gap(10),
            Expanded(child: Text(title, style: GoogleFonts.dmSans(
              fontSize: 14, fontWeight: FontWeight.w600, color: color,
            ))),
            Icon(Icons.arrow_forward_ios_rounded, size: 14,
                color: PigeonColors.textTertiary(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildSetupStep(BuildContext context, String num, String title,
      String desc, IconData icon, Color color, int delayMs) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PigeonColors.glassFill(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PigeonColors.glassBorder(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.12),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Center(child: Text(num, style: GoogleFonts.outfit(
              fontSize: 16, fontWeight: FontWeight.w800, color: color,
            ))),
          ),
          const Gap(14),
          Icon(icon, size: 20, color: color),
          const Gap(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.outfit(
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: PigeonColors.textPrimary(context),
                )),
                Text(desc, style: GoogleFonts.dmSans(
                  fontSize: 12, color: PigeonColors.textSecondary(context),
                )),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: Duration(milliseconds: delayMs)).fadeIn().slideX(begin: 0.05);
  }

  Widget _buildThemePreview(BuildContext context, String emoji, String label,
      Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PigeonColors.glassBorder(context)),
        boxShadow: [BoxShadow(color: bg.withValues(alpha: 0.3), blurRadius: 12)],
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 26)),
          const Gap(6),
          Text(label, style: GoogleFonts.dmSans(
            fontSize: 13, fontWeight: FontWeight.w600, color: textColor,
          )),
        ],
      ),
    );
  }

  Widget _buildColorCircle(Color color, String label) {
    return Column(
      children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle, color: color,
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 10)],
          ),
        ),
        const Gap(6),
        Text(label, style: GoogleFonts.dmMono(
          fontSize: 9, color: PigeonColors.textTertiary(context),
        )),
      ],
    );
  }

  Widget _buildCreatorBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PigeonColors.glassFill(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PigeonColors.glassBorder(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.4)),
            ),
            child: ClipOval(
               child: Image.asset('assets/images/creator_profile.png', fit: BoxFit.cover),
            ),
          ),
          const Gap(12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Made with ❤️ by Jaikarthick T. S.',
                  style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600,
                    color: PigeonColors.textPrimary(context)),
                  overflow: TextOverflow.ellipsis,
                ),
                Text('KarthiX Labs • PV-2.5 Fantail',
                  style: GoogleFonts.dmMono(fontSize: 11,
                    color: PigeonColors.textTertiary(context)),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
