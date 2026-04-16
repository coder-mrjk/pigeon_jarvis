import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import '../../widgets/glass/glass_card.dart';
import 'package:url_launcher/url_launcher.dart';

/// PIGEON™ — Professional About Screen
/// © 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String _version = 'PV-2.5 Fantail';
  static const String _buildNumber = '2026.04.15';
  static const String _ownerName = 'Jaikarthick T. S.';
  static const String _companyName = 'KarthiX Labs';
  static const String _copyright = '© 2025–2026 Jaikarthick T. S. | KarthiX Labs';
  static const String _supportEmail = 'tonightgamermrjk@gmail.com';

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: PigeonColors.textPrimary(context)),
        title: Text(
          'ABOUT',
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: PigeonColors.textPrimary(context),
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          color: PigeonColors.bgBase(context),
          gradient: RadialGradient(
            center: const Alignment(0, -0.6),
            radius: 1.5,
            colors: [
              PigeonColors.primaryBlue(context)
                  .withValues(alpha: dark ? 0.08 : 0.12),
              PigeonColors.accentPink(context)
                  .withValues(alpha: dark ? 0.03 : 0.05),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverSafeArea(
              sliver: SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const Gap(20),

                      // ─── App Logo & Branding ────────────────
                      _buildBrandingHeader(context, dark),

                      const Gap(40),

                      // ─── Product Information ────────────────
                      _buildSectionLabel(context, 'PRODUCT'),
                      const Gap(12),
                      GlassCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            _buildInfoTile(
                              context,
                              icon: Icons.info_outline_rounded,
                              iconColor: PigeonColors.primaryBlue(context),
                              title: 'Overview & Mission',
                              subtitle: 'The AI-First Super App',
                              onTap: () => _showSheet(context, 'PIGEON™ Overview', [
                                'PIGEON™ is the world\'s first AI-first social messaging super-app — built to unify real-time messaging, intelligent AI assistance, and rich community building into one seamless experience.',
                                '',
                                '• Unified Platform — Real-time messaging, AI assistance, group communication, community building, and a rich social identity layer in a single application.',
                                '',
                                '• AI-Native Architecture — AI is integrated from the ground up, not as an afterthought. JARVIS AI is embedded in every conversation.',
                                '',
                                '• Zero-Cost Model — Free to use forever. No ads, no subscriptions, no paywalls. Your experience is never interrupted.',
                                '',
                                '• Cross-Platform — Native performance on Android, iOS, Web, Windows, macOS, and Linux.',
                              ]),
                            ),
                            _buildDivider(context),
                            _buildInfoTile(
                              context,
                              icon: Icons.architecture_rounded,
                              iconColor: PigeonColors.amber(context),
                              title: 'System Architecture',
                              subtitle: 'Tech stack & infrastructure',
                              onTap: () => _showSheet(context, 'System Architecture', [
                                'PIGEON is engineered for high performance, scalability, and security:',
                                '',
                                '• Frontend — Flutter 3 with Riverpod state management',
                                '• UI Engine — Custom PIGEON™ Glass Design System (Apple Tahoe-inspired)',
                                '• Backend — Firebase Authentication & Cloud Firestore',
                                '• AI Engine — JARVIS powered by Gemini & OpenAI (user-owned keys)',
                                '• Routing — GoRouter with deep linking support',
                                '• Cross-Platform — Android, iOS, Web, Windows, macOS, Linux',
                                '• Deployment — Google Cloud Platform (GCP)',
                                '• Security — AES-256 encrypted key storage',
                              ]),
                            ),
                            _buildDivider(context),
                            _buildInfoTile(
                              context,
                              icon: Icons.featured_play_list_rounded,
                              iconColor: PigeonColors.violet(context),
                              title: 'Core Features',
                              subtitle: 'Messaging, AI & Communities',
                              onTap: () => _showSheet(context, 'Core Features', [
                                '• Real-time 1:1 and group chats with typing indicators and read receipts',
                                '• Advanced message reactions, threaded replies, and pinning',
                                '• JARVIS AI with 8 persona modes embedded in every conversation',
                                '• Smart AI message suggestions based on context',
                                '• Unified Community spaces with admin roles',
                                '• Instagram-style profile customization with bio links & story highlights',
                                '• Full Dark, Light, and True AMOLED theme support',
                                '• Linked Devices with remote session management',
                                '• Public/Private account visibility controls',
                              ]),
                            ),
                            _buildDivider(context),
                            _buildInfoTile(
                              context,
                              icon: Icons.auto_awesome_rounded,
                              iconColor: PigeonColors.aiCyan(context),
                              title: 'JARVIS AI Engine',
                              subtitle: 'Powered by your own API keys',
                              onTap: () => _showSheet(context, 'JARVIS AI Engine', [
                                'JARVIS is PIGEON\'s intelligent AI assistant, embedded globally across every chat, group, and community.',
                                '',
                                '• Invoke instantly with @JarvisAI mid-conversation',
                                '• 8 Persona Modes — Casual, Professional, Creative, Debate, Storyteller, Study/Quiz, ELI5, Writing',
                                '• User-Owned Keys — Runs on your personal Gemini or OpenAI API keys',
                                '• Zero Throttling — Unlimited quota, no rate limits',
                                '• End-to-End Security — AES-256 encrypted key storage on Firebase',
                                '• Privacy First — PIGEON never logs or reads your prompts',
                              ]),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

                      const Gap(24),

                      // ─── The Creator ────────────────
                      _buildSectionLabel(context, 'THE CREATOR'),
                      const Gap(12),
                      _buildCreatorCard(context, dark),

                      // ─── Security & Legal ────────────────
                      _buildSectionLabel(context, 'SECURITY & LEGAL'),
                      const Gap(12),
                      GlassCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            _buildInfoTile(
                              context,
                              icon: Icons.shield_rounded,
                              iconColor: PigeonColors.green(context),
                              title: 'Privacy & Security',
                              subtitle: 'Your data stays yours',
                              onTap: () => _showSheet(context, 'Privacy & Security', [
                                'PIGEON™ is built with privacy as a core principle. We collect the absolute minimum data required to operate.',
                                '',
                                '• Minimal Data Collection — Only email, username, messages, and presence status',
                                '• No Data Sales — We do not sell data to third parties under any circumstances',
                                '• Zero Advertising — Absolute zero ads, telemetry, or behavioral tracking',
                                '• Session Transparency — Full session visibility via Linked Devices in Settings',
                                '• Remote Control — Remote session termination available for any logged-in device',
                                '• Local-First — API keys and sensitive data are never transmitted to PIGEON servers',
                              ]),
                            ),
                            _buildDivider(context),
                            _buildInfoTile(
                              context,
                              icon: Icons.gavel_rounded,
                              iconColor: PigeonColors.red(context),
                              title: 'Terms & Policies',
                              subtitle: 'Legal and community guidelines',
                              onTap: () => _showSheet(context, 'Terms & Policies', [
                                'By using PIGEON™, you agree to the following terms:',
                                '',
                                '• Use the platform for lawful communication only',
                                '• Refrain from harassment, spamming, or impersonation',
                                '• Take responsibility for the protection of your personal AI API keys',
                                '• Account deletion permanently drops all associated Firestore data',
                                '',
                                'PIGEON™ reserves the right to suspend or terminate accounts that violate community standards.',
                              ]),
                            ),
                            _buildDivider(context),
                            _buildInfoTile(
                              context,
                              icon: Icons.copyright_rounded,
                              iconColor: PigeonColors.primaryBlue(context),
                              title: 'Intellectual Property',
                              subtitle: 'Ownership & trademarks',
                              onTap: () => _showSheet(context, 'Intellectual Property', [
                                'PIGEON™ is the exclusive intellectual property of $_ownerName.',
                                '',
                                '• All rights reserved worldwide',
                                '• The PIGEON™ name, logo, Glass Design System, and JARVIS AI engine are proprietary assets',
                                '• Unauthorized reproduction, distribution, or modification is strictly prohibited',
                                '• The PIGEON™ Glass Design System is a proprietary UI framework designed and engineered by $_ownerName',
                                '',
                                '$_copyright. All Rights Reserved.',
                              ]),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),

                      const Gap(24),

                      // ─── Support & Resources ────────────────
                      _buildSectionLabel(context, 'SUPPORT'),
                      const Gap(12),
                      GlassCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            _buildInfoTile(
                              context,
                              icon: Icons.mail_outline_rounded,
                              iconColor: PigeonColors.accentPink(context),
                              title: 'Contact Support',
                              subtitle: _supportEmail,
                              onTap: () {},
                            ),
                            _buildDivider(context),
                            _buildInfoTile(
                              context,
                              icon: Icons.code_rounded,
                              iconColor: PigeonColors.textSecondary(context),
                              title: 'Open Source Licenses',
                              subtitle: 'View third-party software',
                              onTap: () {
                                showLicensePage(
                                  context: context,
                                  applicationName: 'PIGEON™',
                                  applicationVersion: _version,
                                  applicationIcon: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Image.asset(
                                      'assets/images/pigeon_icon_hq.png',
                                      width: 60,
                                      height: 60,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),

                      const Gap(40),

                      // ─── Professional Footer ────────────────
                      _buildProfessionalFooter(context, dark),

                      const Gap(60),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandingHeader(BuildContext context, bool dark) {
    return Column(
      children: [
        // App icon with gradient glow
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: PigeonColors.glassFill(context),
            border: Border.all(
              color: PigeonColors.glassBorder(context),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: PigeonColors.primaryBlue(context)
                    .withValues(alpha: 0.25),
                blurRadius: 40,
                spreadRadius: 8,
              ),
              BoxShadow(
                color: PigeonColors.accentPink(context)
                    .withValues(alpha: 0.12),
                blurRadius: 30,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Image.asset(
              'assets/images/pigeon_icon_hq.png',
              fit: BoxFit.contain,
            ),
          ),
        ).animate()
            .scale(duration: 500.ms, curve: Curves.easeOutBack)
            .fadeIn(),

        const Gap(20),

        // Gradient app name
        ShaderMask(
          shaderCallback: (bounds) => PigeonColors.primaryGradient(context)
              .createShader(bounds),
          child: Text(
            'PIGEON™',
            style: GoogleFonts.outfit(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 3.0,
            ),
          ),
        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),

        const Gap(8),

        // Version badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_rounded,
                size: 14,
                color: PigeonColors.primaryBlue(context),
              ),
              const Gap(6),
              Text(
                '$_version  •  Build $_buildNumber',
                style: GoogleFonts.dmMono(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: PigeonColors.primaryBlue(context),
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),

        const Gap(16),

        Text(
          "The world's most intelligent\nsocial messaging platform.",
          textAlign: TextAlign.center,
          style: GoogleFonts.dmSans(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: PigeonColors.textSecondary(context),
            height: 1.5,
          ),
        ).animate().fadeIn(delay: 300.ms),
      ],
    );
  }

  Widget _buildProfessionalFooter(BuildContext context, bool dark) {
    return Column(
      children: [
        // Divider line
        Container(
          width: 60,
          height: 2,
          decoration: BoxDecoration(
            gradient: PigeonColors.primaryGradient(context),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        const Gap(20),

        Text(
          'Designed & Engineered by',
          style: GoogleFonts.dmSans(
            fontSize: 12,
            color: PigeonColors.textTertiary(context),
            letterSpacing: 0.5,
          ),
        ),
        const Gap(6),
        ShaderMask(
          shaderCallback: (bounds) => PigeonColors.primaryGradient(context)
              .createShader(bounds),
          child: Text(
            _ownerName,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const Gap(12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Made in India ',
              style: GoogleFonts.dmSans(
                fontSize: 12,
                color: PigeonColors.textTertiary(context),
              ),
            ),
            const Text('🇮🇳', style: TextStyle(fontSize: 14)),
          ],
        ),
        const Gap(16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: PigeonColors.glassFill(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: PigeonColors.glassBorder(context)),
          ),
          child: Text(
            '$_copyright. All Rights Reserved.',
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: PigeonColors.textTertiary(context),
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildCreatorCard(BuildContext context, bool dark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Creator avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  PigeonColors.primaryBlue(context).withValues(alpha: 0.2),
                  PigeonColors.accentPink(context).withValues(alpha: 0.2),
                  PigeonColors.violet(context).withValues(alpha: 0.15),
                ],
              ),
              border: Border.all(
                color: PigeonColors.primaryBlue(context).withValues(alpha: 0.4),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: PigeonColors.primaryBlue(context).withValues(alpha: 0.15),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Center(
              child: ShaderMask(
                shaderCallback: (bounds) => PigeonColors.primaryGradient(context).createShader(bounds),
                child: Text(
                  'JK',
                  style: GoogleFonts.outfit(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const Gap(16),
          ShaderMask(
            shaderCallback: (bounds) => PigeonColors.primaryGradient(context).createShader(bounds),
            child: Text(
              _ownerName,
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const Gap(6),
          Text(
            'Founder & CEO, $_companyName',
            style: GoogleFonts.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: PigeonColors.textSecondary(context),
            ),
          ),
          const Gap(4),
          Text(
            '14-year-old self-taught developer from Erode, Tamil Nadu',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: PigeonColors.textTertiary(context),
            ),
          ),
          const Gap(16),
          // Details
          _buildCreatorDetail(context, Icons.developer_board_rounded, 'App Creator & Architect', PigeonColors.primaryBlue(context)),
          const Gap(8),
          _buildCreatorDetail(context, Icons.code_rounded, 'Lead Developer & Product Designer', PigeonColors.violet(context)),
          const Gap(8),
          _buildCreatorDetail(context, Icons.auto_awesome_rounded, 'AI Integration Engineer', PigeonColors.aiCyan(context)),
          const Gap(8),
          _buildCreatorDetail(context, Icons.business_rounded, _companyName, PigeonColors.amber(context)),
          const Gap(8),
          _buildCreatorDetail(context, Icons.school_rounded, 'CS Academy School, Erode', PigeonColors.green(context)),
          const Gap(8),
          _buildCreatorDetail(context, Icons.location_on_outlined, 'Erode, Tamil Nadu, India 🇮🇳', PigeonColors.green(context)),
          const Gap(8),
          _buildCreatorDetail(context, Icons.mail_outline_rounded, _supportEmail, PigeonColors.accentPink(context)),
          const Gap(14),
          // Social Links
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSocialChipTap(context, Icons.code_rounded, 'coder-mrjk', PigeonColors.textPrimary(context),
                'https://github.com/coder-mrjk'),
              const Gap(8),
              _buildSocialChipTap(context, Icons.camera_alt_rounded, 'ton1ghtgamer_.dmg', PigeonColors.accentPink(context),
                'https://instagram.com/ton1ghtgamer_.dmg'),
              const Gap(8),
              _buildSocialChipTap(context, Icons.language_rounded, 'Website', PigeonColors.primaryBlue(context),
                'https://karthix-labs.web.app'),
            ],
          ),
          const Gap(14),
          // Parents' Dedication
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PigeonColors.accentPink(context).withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: PigeonColors.accentPink(context).withValues(alpha: 0.15)),
            ),
            child: Column(
              children: [
                Icon(Icons.favorite_rounded, size: 18, color: PigeonColors.accentPink(context)),
                const Gap(6),
                Text(
                  'Dedicated to my parents',
                  style: GoogleFonts.outfit(
                    fontSize: 13, fontWeight: FontWeight.w700,
                    color: PigeonColors.textPrimary(context),
                  ),
                ),
                const Gap(4),
                Text(
                  'P. S. Tamilselvam & S. Shanthi',
                  style: GoogleFonts.dmSans(
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: PigeonColors.accentPink(context),
                  ),
                ),
                const Gap(2),
                Text(
                  'Who believed in me and supported my dreams',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: PigeonColors.textTertiary(context),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const Gap(16),
          // Vision statement
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PigeonColors.primaryBlue(context).withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: PigeonColors.primaryBlue(context).withValues(alpha: 0.15),
              ),
            ),
            child: Column(
              children: [
                Icon(Icons.format_quote_rounded, color: PigeonColors.primaryBlue(context).withValues(alpha: 0.4), size: 20),
                const Gap(6),
                Text(
                  '"I built PIGEON to prove that age is no barrier to building world-class software — a platform that\'s smarter, more private, and forever free."',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: PigeonColors.textSecondary(context),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.1);
  }

  Widget _buildCreatorDetail(BuildContext context, IconData icon, String text, Color color) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: color.withValues(alpha: 0.12),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
        const Gap(12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: PigeonColors.textPrimary(context),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      debugPrint('[PIGEON About] Could not open: $url');
    }
  }

  Widget _buildSocialChipTap(BuildContext context, IconData icon, String label, Color color, String url) {
    return GestureDetector(
      onTap: () => _openUrl(url),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const Gap(4),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: PigeonColors.textTertiary(context),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildInfoTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.15),
          shape: BoxShape.circle,
          border: Border.all(
            color: iconColor.withValues(alpha: 0.25),
          ),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: GoogleFonts.dmSans(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: PigeonColors.textPrimary(context),
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          subtitle,
          style: GoogleFonts.dmSans(
            fontSize: 13,
            color: PigeonColors.textSecondary(context),
          ),
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: PigeonColors.textTertiary(context),
      ),
      onTap: onTap,
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 80,
      endIndent: 20,
      color: PigeonColors.glassBorder(context),
    );
  }

  /// Shows a glass bottom sheet with details
  void _showSheet(BuildContext context, String title, List<String> bulletPoints) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final dark = PigeonColors.isDark(context);
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          decoration: BoxDecoration(
            color: dark
                ? PigeonColors.darkBgSurface.withValues(alpha: 0.85)
                : PigeonColors.lightGlassFillHeavy,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border(
              top: BorderSide(
                color: PigeonColors.glassBorder(context),
                width: 1,
              ),
            ),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: PigeonColors.textTertiary(context).withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const Gap(24),
                      Text(
                        title,
                        style: GoogleFonts.outfit(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: PigeonColors.textPrimary(context),
                        ),
                      ),
                      const Gap(16),
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: bulletPoints.map((pt) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                pt,
                                style: GoogleFonts.dmSans(
                                  fontSize: 15,
                                  color: PigeonColors.textSecondary(context),
                                  height: 1.5,
                                ),
                              ),
                            )).toList(),
                          ),
                        ),
                      ),
                      const Gap(24),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            backgroundColor: PigeonColors.primaryBlue(context)
                                .withValues(alpha: 0.15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            'Got it',
                            style: GoogleFonts.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: PigeonColors.primaryBlue(context),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
