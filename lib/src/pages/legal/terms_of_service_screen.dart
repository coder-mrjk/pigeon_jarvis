import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';

/// PIGEON™ — In-App Terms of Service
/// © 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.
class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  static const String _lastUpdated = 'April 15, 2026';
  static const String _email = 'tonightgamermrjk@gmail.com';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      appBar: AppBar(
        backgroundColor: PigeonColors.bgBase(context),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: PigeonColors.textPrimary(context), size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'TERMS OF SERVICE',
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: PigeonColors.textPrimary(context),
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  PigeonColors.primaryBlue(context).withValues(alpha: 0.12),
                  PigeonColors.violet(context).withValues(alpha: 0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PigeonColors.glassBorder(context)),
            ),
            child: Column(
              children: [
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12),
                    border: Border.all(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3)),
                  ),
                  child: Icon(Icons.description_rounded, color: PigeonColors.primaryBlue(context), size: 24),
                ),
                const Gap(12),
                Text('PIGEON™ Terms of Service', style: GoogleFonts.outfit(
                  fontSize: 20, fontWeight: FontWeight.w700,
                  color: PigeonColors.textPrimary(context),
                )),
                const Gap(6),
                Text('Last updated: $_lastUpdated', style: GoogleFonts.dmSans(
                  fontSize: 12, color: PigeonColors.textTertiary(context),
                )),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms),

          const Gap(24),

          _buildSection(context, '1. Acceptance of Terms',
            'By creating an account or using PIGEON™ ("the App"), you agree to be bound by these Terms of Service ("Terms"). '
            'If you do not agree with any part of these Terms, you must not use the App.\n\n'
            'PIGEON is developed and maintained by Jaikarthick T. S. under KarthiX Labs.'),

          _buildSection(context, '2. Description of Service',
            'PIGEON is a private, AI-powered social messaging platform that provides:\n\n'
            '• Real-time text messaging (1:1 and group)\n'
            '• AI assistant (JARVIS) powered by user-provided API keys\n'
            '• Group and community management\n'
            '• Profile management and social features\n'
            '• Multi-device session management\n\n'
            'The App is provided "as-is" and is continuously evolving.'),

          _buildSection(context, '3. User Accounts',
            '• You must provide accurate, current, and complete information during registration.\n'
            '• You are responsible for maintaining the confidentiality of your account.\n'
            '• You are responsible for all activities that occur under your account.\n'
            '• You must not create accounts using automated means or under false pretenses.\n'
            '• Display names and usernames must not be offensive, impersonate others, or violate any rights.\n'
            '• KarthiX Labs reserves the right to suspend or delete accounts that violate these Terms.'),

          _buildSection(context, '4. Acceptable Use',
            'You agree NOT to use PIGEON to:\n\n'
            '🚫 Send spam, phishing, or unsolicited messages\n'
            '🚫 Harass, bully, threaten, or intimidate others\n'
            '🚫 Share illegal, harmful, abusive, or inappropriate content\n'
            '🚫 Impersonate any person or entity\n'
            '🚫 Attempt to hack, exploit, or compromise the App\'s security\n'
            '🚫 Use the AI features to generate harmful, illegal, or deceptive content\n'
            '🚫 Reverse-engineer, decompile, or disassemble the App\n'
            '🚫 Use automated bots or scripts to interact with the App'),

          _buildSection(context, '5. AI Features & API Keys',
            '• JARVIS AI features require YOUR OWN API keys (Google Gemini / OpenAI).\n'
            '• You are responsible for obtaining and managing your API keys and any costs they incur.\n'
            '• PIGEON encrypts your keys (AES-256) but does not guarantee against all types of security breaches.\n'
            '• You are responsible for the content you generate using AI features.\n'
            '• PIGEON is not responsible for the accuracy, reliability, or appropriateness of AI-generated responses.\n'
            '• You must comply with the respective API providers\' terms of service.'),

          _buildSection(context, '6. Content & Messages',
            '• You retain ownership of content you create and send through PIGEON.\n'
            '• By using the App, you grant KarthiX Labs a limited license to store and transmit your content for the purpose of providing the service.\n'
            '• Messages can be edited (within 15 minutes) or deleted by users.\n'
            '• Deleted messages are permanently removed from the database.\n'
            '• PIGEON does not actively monitor message content but may act on reported violations.'),

          _buildSection(context, '7. Groups & Communities',
            '• Group creators have full administrative control over their groups.\n'
            '• Maximum group size: 10 members. Maximum groups per user: 5.\n'
            '• Group creators cannot be removed from their own groups.\n'
            '• Only mutual followers can be invited to groups.\n'
            '• Community features are under development and subject to change.'),

          _buildSection(context, '8. Intellectual Property',
            '• PIGEON™, the PIGEON logo, PIGEON Glass Design System, and all associated branding are trademarks of KarthiX Labs.\n'
            '• The App source code, design, and documentation are the intellectual property of Jaikarthick T. S.\n'
            '• You may not copy, modify, distribute, or create derivative works without written permission.'),

          _buildSection(context, '9. Privacy',
            'Your use of PIGEON is also governed by our Privacy Policy, which describes how we collect, use, and protect your information. '
            'By using the App, you consent to the practices described in the Privacy Policy.'),

          _buildSection(context, '10. Limitation of Liability',
            '• PIGEON is provided "AS IS" without warranties of any kind.\n'
            '• KarthiX Labs is not liable for any direct, indirect, incidental, or consequential damages.\n'
            '• We do not guarantee uninterrupted or error-free service.\n'
            '• We are not responsible for any data loss, security breaches, or third-party service failures.\n'
            '• The App is developed by a solo developer and support is provided on a best-effort basis.'),

          _buildSection(context, '11. Termination',
            '• You may delete your account at any time from Settings.\n'
            '• KarthiX Labs may suspend or terminate your access if you violate these Terms.\n'
            '• Upon termination, your data will be deleted in accordance with our Privacy Policy.\n'
            '• Sections regarding intellectual property and liability survive termination.'),

          _buildSection(context, '12. Changes to Terms',
            'We may update these Terms from time to time. Users will be notified of significant changes through in-app notifications. '
            'Continued use of PIGEON after changes constitutes acceptance of the updated Terms.'),

          _buildSection(context, '13. Governing Law',
            'These Terms are governed by the laws of India. Any disputes shall be resolved in the courts of Erode, Tamil Nadu, India.'),

          _buildSection(context, '14. Contact',
            'For questions or concerns about these Terms, contact:\n\n'
            '📧 Email: $_email\n'
            '🌐 Website: ai-pigeon.web.app\n'
            '🏢 KarthiX Labs — Erode, Tamil Nadu, India'),

          const Gap(20),

          // Footer
          Center(
            child: Text('© 2025–2026 Jaikarthick T. S. | KarthiX Labs',
              style: GoogleFonts.dmSans(fontSize: 11, color: PigeonColors.textTertiary(context)),
            ),
          ),
          const Gap(40),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.outfit(
            fontSize: 16, fontWeight: FontWeight.w700,
            color: PigeonColors.textPrimary(context),
          )),
          const Gap(8),
          Text(content, style: GoogleFonts.dmSans(
            fontSize: 14, color: PigeonColors.textSecondary(context), height: 1.6,
          )),
        ],
      ),
    );
  }
}
