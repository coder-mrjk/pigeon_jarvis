import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import '../../widgets/glass/glass_card.dart';

/// PIGEON™ — Help Center Screen
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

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
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: PigeonColors.textPrimary(context), size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'HELP CENTER',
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
            center: const Alignment(0, -0.8),
            radius: 1.5,
            colors: [
              PigeonColors.primaryBlue(context)
                  .withValues(alpha: dark ? 0.06 : 0.10),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // ─── Header ────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      PigeonColors.primaryBlue(context).withValues(alpha: 0.15),
                      PigeonColors.accentPink(context).withValues(alpha: 0.08),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: PigeonColors.glassBorder(context),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: PigeonColors.primaryGradient(context),
                        boxShadow: [
                          BoxShadow(
                            color: PigeonColors.primaryBlue(context)
                                .withValues(alpha: 0.3),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.support_agent_rounded,
                          color: Colors.white, size: 26),
                    ),
                    const Gap(16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'How can we help?',
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: PigeonColors.textPrimary(context),
                            ),
                          ),
                          const Gap(4),
                          Text(
                            'Browse common questions or reach out directly.',
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              color: PigeonColors.textSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05),

              const Gap(24),

              // ─── FAQ Section ────────────────
              Text(
                'FREQUENTLY ASKED QUESTIONS',
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: PigeonColors.textTertiary(context),
                  letterSpacing: 1.5,
                ),
              ),
              const Gap(12),

              _buildFAQTile(
                context,
                question: 'How do I start a chat?',
                answer: 'Tap the compose button (✏️) on the home screen and enter the email address or username of the person you want to chat with. If they have a public account, you can also search by username in the Search tab.',
                icon: Icons.chat_bubble_outline_rounded,
                color: PigeonColors.primaryBlue(context),
                delay: 100,
              ),

              _buildFAQTile(
                context,
                question: 'How do I use JARVIS AI?',
                answer: 'JARVIS is available in every chat. Simply type @JarvisAI followed by your message, or switch to the AI tab in the bottom navigation. You\'ll need to add your own Gemini or OpenAI API key in the AI settings.',
                icon: Icons.auto_awesome_rounded,
                color: PigeonColors.aiCyan(context),
                delay: 150,
              ),

              _buildFAQTile(
                context,
                question: 'How do notifications work?',
                answer: 'PIGEON uses local push notifications to alert you of new messages. Make sure notifications are enabled in Profile → Notifications. On web, grant browser notification permission when prompted.',
                icon: Icons.notifications_outlined,
                color: PigeonColors.amber(context),
                delay: 200,
              ),

              _buildFAQTile(
                context,
                question: 'What is a private account?',
                answer: 'When your account is private, only friends can see your full profile details and chat with you directly. Non-friends can only find you by email. Public accounts allow anyone to search by username and view your profile.',
                icon: Icons.lock_outline_rounded,
                color: PigeonColors.green(context),
                delay: 250,
              ),

              _buildFAQTile(
                context,
                question: 'How do I manage linked devices?',
                answer: 'Go to Profile → Linked Devices to see all sessions logged into your account. You can remotely remove sessions you don\'t recognize for security.',
                icon: Icons.devices_rounded,
                color: PigeonColors.violet(context),
                delay: 300,
              ),

              _buildFAQTile(
                context,
                question: 'How do I add friends?',
                answer: 'You can add friends by searching for their username or email in the Search tab. You can also add friends via the "Start New Chat" compose button. Friends are mutual — both users are added to each other\'s friends list.',
                icon: Icons.person_add_outlined,
                color: PigeonColors.accentPink(context),
                delay: 350,
              ),

              const Gap(24),

              // ─── System Info ────────────────
              Text(
                'SYSTEM INFORMATION',
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: PigeonColors.textTertiary(context),
                  letterSpacing: 1.5,
                ),
              ),
              const Gap(12),

              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildInfoRow(context, 'App Version', 'PV-2.5 Fantail'),
                    _buildInfoRow(context, 'Build', '2026.04.15'),
                    _buildInfoRow(context, 'Platform', _getPlatformName()),
                    _buildInfoRow(context, 'UI Engine', 'PIGEON™ Glass Design System'),
                    _buildInfoRow(context, 'Backend', 'Firebase / GCP'),
                  ],
                ),
              ).animate().fadeIn(delay: 400.ms),

              const Gap(24),

              // ─── Contact Support ────────────────
              Text(
                'CONTACT US',
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: PigeonColors.textTertiary(context),
                  letterSpacing: 1.5,
                ),
              ),
              const Gap(12),

              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: PigeonColors.primaryGradient(context),
                          boxShadow: [
                            BoxShadow(
                              color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.bug_report_rounded, color: Colors.white, size: 22),
                      ),
                      title: Text(
                        'Report a Bug',
                        style: GoogleFonts.dmSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: PigeonColors.textPrimary(context),
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Found something broken? Let us know!',
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: PigeonColors.textSecondary(context),
                          ),
                        ),
                      ),
                      trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16,
                          color: PigeonColors.textTertiary(context)),
                      onTap: () => context.push('/profile/feedback'),
                    ),
                    Divider(height: 1, indent: 80, endIndent: 20,
                        color: PigeonColors.glassBorder(context)),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: PigeonColors.accentPink(context).withValues(alpha: 0.12),
                          border: Border.all(
                            color: PigeonColors.accentPink(context).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Icon(Icons.email_rounded,
                            color: PigeonColors.accentPink(context), size: 22),
                      ),
                      title: Text(
                        'Email Support',
                        style: GoogleFonts.dmSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: PigeonColors.textPrimary(context),
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'tonightgamermrjk@gmail.com',
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: PigeonColors.primaryBlue(context),
                          ),
                        ),
                      ),
                      trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16,
                          color: PigeonColors.textTertiary(context)),
                      onTap: () {},
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 450.ms),

              const Gap(80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFAQTile(
    BuildContext context, {
    required String question,
    required String answer,
    required IconData icon,
    required Color color,
    required int delay,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: EdgeInsets.zero,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withValues(alpha: 0.25)),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            title: Text(
              question,
              style: GoogleFonts.dmSans(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: PigeonColors.textPrimary(context),
              ),
            ),
            iconColor: PigeonColors.textTertiary(context),
            collapsedIconColor: PigeonColors.textTertiary(context),
            children: [
              Text(
                answer,
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: PigeonColors.textSecondary(context),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideY(begin: 0.05);
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: PigeonColors.textTertiary(context),
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: PigeonColors.textPrimary(context),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _getPlatformName() {
    if (kIsWeb) return 'Web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android: return 'Android';
      case TargetPlatform.iOS: return 'iOS';
      case TargetPlatform.macOS: return 'macOS';
      case TargetPlatform.windows: return 'Windows';
      case TargetPlatform.linux: return 'Linux';
      default: return 'Unknown';
    }
  }
}
