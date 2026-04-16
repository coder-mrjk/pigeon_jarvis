import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';

/// PIGEON™ — In-App Privacy Policy
/// © 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
          'PRIVACY POLICY',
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
                  PigeonColors.green(context).withValues(alpha: 0.12),
                  PigeonColors.primaryBlue(context).withValues(alpha: 0.06),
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
                    color: PigeonColors.green(context).withValues(alpha: 0.12),
                    border: Border.all(color: PigeonColors.green(context).withValues(alpha: 0.3)),
                  ),
                  child: Icon(Icons.privacy_tip_rounded, color: PigeonColors.green(context), size: 24),
                ),
                const Gap(12),
                Text('PIGEON™ Privacy Policy', style: GoogleFonts.outfit(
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

          _buildSection(context, '1. Introduction',
            'PIGEON™ ("the App") is a private, AI-powered messaging platform created by Jaikarthick T. S. and operated by KarthiX Labs. '
            'This Privacy Policy explains how we collect, use, protect, and share your information when you use PIGEON.\n\n'
            'We are committed to protecting your privacy. PIGEON is built with privacy-first principles — we do not sell, trade, or mine your data.'),

          _buildSection(context, '2. Information We Collect',
            '• Account Information: Name, username, email address, and avatar you provide during registration.\n'
            '• Messages: Text messages sent between users and in groups. Messages are stored in Firebase Firestore.\n'
            '• AI Interactions: Prompts sent to JARVIS AI using YOUR own API keys. PIGEON does not read, store, or log your AI conversations beyond the chat display.\n'
            '• Device Information: Device model, OS version, and browser type (collected for linked device management).\n'
            '• Usage Data: General interaction patterns such as last seen time and online status (configurable by user).'),

          _buildSection(context, '3. How We Use Your Information',
            '• To create and manage your PIGEON account\n'
            '• To deliver real-time messaging features\n'
            '• To provide AI assistant functionality via your own API keys\n'
            '• To manage linked devices and session security\n'
            '• To send notifications about messages and activities\n'
            '• To improve the App and fix bugs (via anonymized feedback reports)'),

          _buildSection(context, '4. AI & API Key Privacy',
            '• PIGEON uses a BYOK (Bring Your Own Key) model for AI features.\n'
            '• Your API keys (Google Gemini / OpenAI) are encrypted with AES-256 before storage.\n'
            '• Keys are only decrypted server-side for the duration of each API request.\n'
            '• PIGEON does NOT read, log, or analyze your AI prompts or responses.\n'
            '• You can delete your API keys from Settings at any time.'),

          _buildSection(context, '5. Data Storage & Security',
            '• All data is stored on Google Cloud Platform via Firebase (Firestore, Auth).\n'
            '• Data is protected by Firebase Security Rules and SSL/TLS encryption in transit.\n'
            '• API keys are encrypted at rest using AES-256.\n'
            '• We implement industry-standard security measures to protect against unauthorized access.'),

          _buildSection(context, '6. Your Privacy Controls',
            '• Toggle your account between Public and Private\n'
            '• Control visibility of Last Seen timestamp\n'
            '• Show or hide Online status indicator\n'
            '• Enable or disable Read Receipts\n'
            '• Block any user at any time\n'
            '• Delete your account and all associated data\n'
            '• Manage and remotely log out linked devices'),

          _buildSection(context, '7. Third-Party Services',
            '• Google Firebase (Authentication, Firestore, Hosting)\n'
            '• Google Cloud Platform (Infrastructure)\n'
            '• Google Gemini API (AI features — via user\'s own key)\n'
            '• OpenAI API (AI features — via user\'s own key)\n'
            '• EmailJS (Bug report email forwarding)\n\n'
            'We do not share your data with advertisers, data brokers, or any unauthorized third parties.'),

          _buildSection(context, '8. Data Retention',
            '• Account data is retained as long as your account is active.\n'
            '• Messages are retained in Firestore until deleted by users.\n'
            '• Deleted messages are permanently removed from the database.\n'
            '• Session data expires after 30 days of inactivity.\n'
            '• You may request complete data deletion by contacting us.'),

          _buildSection(context, '9. Children\'s Privacy',
            'PIGEON is designed for users of all ages. We do not knowingly collect personal information from children under 13 without parental consent. '
            'If you believe a child under 13 has provided us personal information, please contact us immediately.'),

          _buildSection(context, '10. Changes to This Policy',
            'We may update this Privacy Policy from time to time. Users will be notified of significant changes through in-app notifications. '
            'Continued use of PIGEON after changes constitutes acceptance of the updated policy.'),

          _buildSection(context, '11. Contact Us',
            'If you have any questions about this Privacy Policy, please contact:\n\n'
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
