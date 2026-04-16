import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import '../../widgets/glass/glass_card.dart';

/// PIGEON™ — In-App Feature Guide / Onboarding Booklet
/// A comprehensive, interactive walkthrough of all features.
/// © 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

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
          'USER GUIDE',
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
                  .withValues(alpha: dark ? 0.06 : 0.10),
              PigeonColors.accentPink(context)
                  .withValues(alpha: dark ? 0.02 : 0.04),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            physics: const BouncingScrollPhysics(),
            children: [
              // ─── Welcome Header ────────────────
              _buildWelcomeHeader(context, dark),
              const Gap(28),

              // ─── Quick Start ────────────────
              _buildSectionTitle(context, '🚀 QUICK START'),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.person_add_rounded,
                color: PigeonColors.primaryBlue(context),
                title: 'Create Your Account',
                steps: [
                  '1. Open PIGEON™ and tap "Get Started"',
                  '2. Sign in with Google (one tap) or Email/Password',
                  '3. Choose your display name and unique @username',
                  '4. Pick your avatar — emoji, initials, or color',
                  '5. You\'re ready! Start chatting.',
                ],
                delay: 0,
              ),
              const Gap(12),

              // ─── Messaging ────────────────
              _buildSectionTitle(context, '💬 MESSAGING'),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.chat_rounded,
                color: PigeonColors.primaryBlue(context),
                title: 'Real-Time Chatting',
                steps: [
                  '• Tap ✏️ button → "New Chat" to start a conversation',
                  '• Messages are sent and received instantly',
                  '• See typing indicators, read receipts, and delivery status',
                  '• Swipe right on any message to reply directly',
                  '• Long-press a message for reactions, pin, star, edit, or delete',
                ],
                delay: 50,
              ),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.text_format_rounded,
                color: PigeonColors.violet(context),
                title: 'Message Formatting',
                steps: [
                  '*Bold text* → Bold text',
                  '_Italic text_ → Italic text',
                  '~Strikethrough~ → Strikethrough',
                  '`Code` → Code',
                  '```Code Block``` → Formatted code',
                  '> Quote → Block quote',
                ],
                delay: 100,
              ),
              const Gap(12),

              // ─── JARVIS AI ────────────────
              _buildSectionTitle(context, '🤖 JARVIS AI'),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.auto_awesome_rounded,
                color: PigeonColors.aiCyan(context),
                title: 'Your AI Assistant',
                steps: [
                  '• JARVIS runs on YOUR own API keys (Gemini / OpenAI)',
                  '• Go to Settings → AI Keys to add your keys',
                  '• Get free Gemini keys at aistudio.google.com',
                  '• Keys are AES-256 encrypted — your data stays private',
                  '• PIGEON never reads your prompts or responses',
                ],
                delay: 150,
              ),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.psychology_rounded,
                color: PigeonColors.accentPink(context),
                title: '8 AI Persona Modes',
                steps: [
                  '💬 Casual — Friendly everyday chat',
                  '🏢 Professional — Formal and structured',
                  '🎨 Creative — Imaginative and expressive',
                  '⚔️ Debate — Explores both sides of arguments',
                  '📖 Storyteller — Collaborative storytelling',
                  '📚 Study/Quiz — Learning & self-testing',
                  '👶 ELI5 — Simple explanations',
                  '✍️ Writing Assistant — Draft, edit, rewrite',
                ],
                delay: 200,
              ),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.alternate_email_rounded,
                color: PigeonColors.amber(context),
                title: 'JARVIS in Chats',
                steps: [
                  '• Type @JarvisAI in any chat or group',
                  '• JARVIS responds in real-time (word by word)',
                  '• Use Auto mode — tries Gemini first, falls back to GPT',
                  '• Available in 1:1 chats, groups, and standalone AI screen',
                ],
                delay: 250,
              ),
              const Gap(12),

              // ─── Groups ────────────────
              _buildSectionTitle(context, '👥 GROUPS'),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.group_add_rounded,
                color: PigeonColors.green(context),
                title: 'Group Chats',
                steps: [
                  '• Create up to 5 groups with up to 10 members each',
                  '• Go to Groups tab → ✏️ → "Create Group Chat"',
                  '• Choose name, description, and avatar',
                  '• Select members from your mutual friends list',
                  '• Roles: Creator 👑, Admin ⭐, Member',
                  '• Creator has full control — can never be removed',
                ],
                delay: 300,
              ),
              const Gap(12),

              // ─── Profile ────────────────
              _buildSectionTitle(context, '👤 YOUR PROFILE'),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.person_rounded,
                color: PigeonColors.primaryBlue(context),
                title: 'Profile Customization',
                steps: [
                  '• Edit your display name, bio, and about section',
                  '• Choose avatar style: emoji, initials, or color',
                  '• Pick your profile banner color',
                  '• Add social links (GitHub, Twitter, LinkedIn, etc.)',
                  '• Share your profile via QR code',
                  '• Track followers, following, and profile views',
                ],
                delay: 350,
              ),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.people_rounded,
                color: PigeonColors.accentPink(context),
                title: 'Following & Friends',
                steps: [
                  '• Search for users → tap Follow',
                  '• Mutual follow = Friends (both users follow each other)',
                  '• Private accounts need follow request approval',
                  '• Public accounts allow anyone to follow instantly',
                  '• Only mutual friends can be invited to groups',
                ],
                delay: 400,
              ),
              const Gap(12),

              // ─── Privacy & Security ────────────────
              _buildSectionTitle(context, '🔒 PRIVACY & SECURITY'),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.shield_rounded,
                color: PigeonColors.green(context),
                title: 'Your Privacy Controls',
                steps: [
                  '• Toggle Public / Private account in Settings',
                  '• Control who sees your Last Seen timestamp',
                  '• Show or hide Online status indicator',
                  '• Toggle Read Receipts (blue checkmarks)',
                  '• Block any user from your profile or chat',
                  '• Report inappropriate content via long-press',
                ],
                delay: 450,
              ),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.devices_rounded,
                color: PigeonColors.violet(context),
                title: 'Linked Devices',
                steps: [
                  '• Settings → Linked Devices shows all active sessions',
                  '• See device name, platform, and last active time',
                  '• Your current device is marked with "This Device"',
                  '• Tap 🗑️ to remotely log out any device instantly',
                  '• Sessions expire after 30 days of inactivity',
                ],
                delay: 500,
              ),
              const Gap(12),

              // ─── Themes ────────────────
              _buildSectionTitle(context, '🎨 THEMES'),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.palette_rounded,
                color: PigeonColors.amber(context),
                title: 'Look & Feel',
                steps: [
                  '• Three themes: Light, Dark, and AMOLED',
                  '• Toggle in Profile → Theme button (top right)',
                  '• AMOLED mode = pure black for OLED screens',
                  '• PIGEON Glass Design System for premium look',
                  '• Smooth animations throughout the app',
                ],
                delay: 550,
              ),
              const Gap(12),

              // ─── Tips & Tricks ────────────────
              _buildSectionTitle(context, '💡 PRO TIPS'),
              const Gap(12),
              _buildTipCard(context, '⚡', 'Quick Reply', 'Swipe right on any message for instant reply', 600),
              const Gap(8),
              _buildTipCard(context, '⭐', 'Bookmark', 'Star important messages to find them later', 620),
              const Gap(8),
              _buildTipCard(context, '📌', 'Pin Messages', 'Pin up to 25 messages per chat for quick access', 640),
              const Gap(8),
              _buildTipCard(context, '🤖', 'AI Anywhere', 'Type @JarvisAI in any chat for instant AI help', 660),
              const Gap(8),
              _buildTipCard(context, '✏️', 'Edit Messages', 'Long-press your message within 15 minutes to edit', 680),
              const Gap(8),
              _buildTipCard(context, '📱', 'Multi-Device', 'Log in on multiple devices — all stay in sync', 700),
              const Gap(8),
              _buildTipCard(context, '🔔', 'Inbox Scanner', 'The bell icon shows total unread notifications + follow requests', 720),
              const Gap(8),
              _buildTipCard(context, '🎨', 'Theme Magic', 'Tap the moon/sun icon on Profile to toggle Light/Dark/AMOLED', 740),
              const Gap(8),
              _buildTipCard(context, '🔒', 'Privacy Toggle', 'Switch between Public and Private account anytime in Settings', 760),
              const Gap(8),
              _buildTipCard(context, '📝', 'Notes Row', 'Leave a note on the home screen — your friends see it above their chats', 780),
              const Gap(8),
              _buildTipCard(context, '🕊️', 'Version Names', 'Each PIGEON™ update is named after a real pigeon breed!', 800),
              const Gap(8),
              _buildTipCard(context, '🔗', 'Profile Sharing', 'Share your profile via QR code or direct link', 820),
              const Gap(8),
              _buildTipCard(context, '💬', 'Smart Formatting', 'Use *bold*, _italic_, ~strikethrough~, and `code` in messages', 840),
              const Gap(8),
              _buildTipCard(context, '📥', 'Download App', 'Go to Profile → Download App to get PIGEON™ on Android!', 860),

              const Gap(28),

              // ─── Did You Know? ────────────────
              _buildSectionTitle(context, '🤔 DID YOU KNOW?'),
              const Gap(12),
              _buildDidYouKnowCard(context, '🕊️', 'PIGEON™ is named after carrier pigeons — birds that delivered messages across continents, just like our app delivers your messages across the world.', 880),
              const Gap(8),
              _buildDidYouKnowCard(context, '🧬', 'PIGEON™ was built entirely by a single 14-year-old developer — every line of code, every pixel, every feature.', 900),
              const Gap(8),
              _buildDidYouKnowCard(context, '🔐', 'Your AI API keys are encrypted with AES-256 — the same encryption standard used by banks and governments.', 920),
              const Gap(8),
              _buildDidYouKnowCard(context, '🌍', 'PIGEON™ runs on 6 platforms from a single codebase: Android, iOS, Web, Windows, macOS, and Linux.', 940),
              const Gap(8),
              _buildDidYouKnowCard(context, '🆓', 'PIGEON™ is 100% free — no ads, no subscriptions, no paywalls. Ever.', 960),
              const Gap(8),
              _buildDidYouKnowCard(context, '🏷️', 'Each version is named after a real pigeon breed: Homing → Jacobin → Tumbler → Fantail → Carrier → Pouter → Roller → Trumpeter.', 980),

              const Gap(28),

              // ─── Keyboard Shortcuts ────────────────
              _buildSectionTitle(context, '⌨️ TIPS FOR WEB & DESKTOP'),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.keyboard_rounded,
                color: PigeonColors.primaryBlue(context),
                title: 'Keyboard Shortcuts',
                steps: [
                  '⏎ Enter → Send message',
                  '⇧ + ⏎ → New line in message',
                  'Tab → Switch between input fields',
                  'Esc → Close dialogs and popups',
                  '🔍 Use the search bar to find chats, people, and messages quickly',
                ],
                delay: 1000,
              ),
              const Gap(12),
              _buildGuideCard(
                context,
                icon: Icons.web_rounded,
                color: PigeonColors.violet(context),
                title: 'Web App Tips',
                steps: [
                  '• Access PIGEON™ Web at your deployment URL — no install needed',
                  '• Enable browser notifications for instant message alerts',
                  '• Use DevTools → Application → Clear Site Data to reset the app',
                  '• The web app works on Chrome, Edge, Firefox, and Safari',
                  '• Bookmark the URL for quick access from your desktop',
                ],
                delay: 1050,
              ),

              const Gap(28),

              // ─── Footer ────────────────
              _buildFooter(context),

              const Gap(60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(BuildContext context, bool dark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PigeonColors.primaryBlue(context).withValues(alpha: 0.18),
            PigeonColors.accentPink(context).withValues(alpha: 0.10),
            PigeonColors.violet(context).withValues(alpha: 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: PigeonColors.glassBorder(context),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: PigeonColors.glassFill(context),
              border: Border.all(color: PigeonColors.glassBorder(context)),
              boxShadow: [
                BoxShadow(
                  color: PigeonColors.primaryBlue(context).withValues(alpha: 0.2),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/pigeon_icon_hq.png',
              fit: BoxFit.contain,
            ),
          ),
          const Gap(16),
          ShaderMask(
            shaderCallback: (bounds) =>
                PigeonColors.primaryGradient(context).createShader(bounds),
            child: Text(
              'Welcome to PIGEON™',
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const Gap(8),
          Text(
            'Your complete guide to the world\'s most intelligent\nsocial messaging platform.',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 14,
              color: PigeonColors.textSecondary(context),
              height: 1.5,
            ),
          ),
          const Gap(12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              'PV-2.5 Fantail  •  KarthiX Labs',
              style: GoogleFonts.dmMono(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: PigeonColors.primaryBlue(context),
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05);
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: GoogleFonts.dmSans(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: PigeonColors.textTertiary(context),
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildGuideCard(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required List<String> steps,
    required int delay,
  }) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          initiallyExpanded: false,
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.25)),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          title: Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: PigeonColors.textPrimary(context),
            ),
          ),
          iconColor: PigeonColors.textTertiary(context),
          collapsedIconColor: PigeonColors.textTertiary(context),
          children: steps
              .map((step) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            step,
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              color: PigeonColors.textSecondary(context),
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideY(begin: 0.04);
  }

  Widget _buildTipCard(BuildContext context, String emoji, String title, String description, int delay) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: PigeonColors.textPrimary(context),
                  ),
                ),
                const Gap(2),
                Text(
                  description,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: PigeonColors.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: 0.05);
  }

  Widget _buildFooter(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 2,
          decoration: BoxDecoration(
            gradient: PigeonColors.primaryGradient(context),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        const Gap(16),
        Text(
          'Need more help?',
          style: GoogleFonts.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: PigeonColors.textSecondary(context),
          ),
        ),
        const Gap(6),
        Text(
          'Visit Help Center or email tonightgamermrjk@gmail.com',
          textAlign: TextAlign.center,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            color: PigeonColors.textTertiary(context),
          ),
        ),
        const Gap(16),
        Text(
          '© 2025–2026 Jaikarthick T. S. | KarthiX Labs',
          style: GoogleFonts.dmSans(
            fontSize: 11,
            color: PigeonColors.textTertiary(context),
            letterSpacing: 0.3,
          ),
        ),
      ],
    ).animate().fadeIn(delay: 700.ms);
  }

  Widget _buildDidYouKnowCard(BuildContext context, String emoji, String fact, int delay) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: PigeonColors.amber(context).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: PigeonColors.amber(context).withValues(alpha: 0.25)),
            ),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Did you know?',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: PigeonColors.amber(context),
                    letterSpacing: 0.5,
                  ),
                ),
                const Gap(4),
                Text(
                  fact,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: PigeonColors.textSecondary(context),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: 0.05);
  }
}
