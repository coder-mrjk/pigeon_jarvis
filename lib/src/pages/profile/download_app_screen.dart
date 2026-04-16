import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/pigeon_colors.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/development_dialog.dart';

/// PIGEON™ — Download App Screen
/// © 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.
class DownloadAppScreen extends StatelessWidget {
  const DownloadAppScreen({super.key});

  /// Google Drive direct download links.
  /// Converts a share link (drive.google.com/file/d/ID/view) to:
  /// drive.google.com/uc?export=download&id=ID
  static const String _androidApkUrl = 'https://drive.google.com/uc?export=download&id=1cfL1l9mpRArRcMTH0YnXA_Lmeqi7J2Sz';
  static const String _windowsExeUrl = 'https://drive.google.com/uc?export=download&id=1jOoXVrUG_qIRiV9ThRruslVMi0sCHCwf';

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
          'DOWNLOAD PIGEON™',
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
              PigeonColors.green(context).withValues(alpha: dark ? 0.08 : 0.12),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            physics: const BouncingScrollPhysics(),
            children: [
              // ─── Header ──────────────────────────────
              _buildHeader(context),
              const Gap(32),

              // ─── Android (Active) ──────────────────────────────
              _buildPlatformCard(
                context: context,
                title: 'Android',
                subtitle: 'Available Now (APK)',
                icon: Icons.android_rounded,
                color: PigeonColors.green(context),
                isActive: true,
                onTap: () => _downloadAndroid(context),
                delay: 100,
              ),
              const Gap(16),

              // ─── iOS (Coming Soon) ──────────────────────────────
              _buildPlatformCard(
                context: context,
                title: 'iOS (iPhone / iPad)',
                subtitle: 'Coming Soon to App Store',
                icon: Icons.apple_rounded,
                color: PigeonColors.textPrimary(context),
                isActive: false,
                onTap: () => DevelopmentDialog.show(context, 'PIGEON for iOS'),
                delay: 200,
              ),
              const Gap(16),

              // ─── Windows (Available) ──────────────────────────────
              _buildPlatformCard(
                context: context,
                title: 'Windows',
                subtitle: 'Available Now (EXE)',
                icon: Icons.window_rounded,
                color: PigeonColors.primaryBlue(context),
                isActive: true,
                onTap: () => _downloadWindows(context),
                delay: 300,
              ),
              const Gap(16),

              // ─── macOS (Coming Soon) ──────────────────────────────
              _buildPlatformCard(
                context: context,
                title: 'macOS',
                subtitle: 'Coming to Mac App Store',
                icon: Icons.desktop_mac_rounded,
                color: PigeonColors.violet(context),
                isActive: false,
                onTap: () => DevelopmentDialog.show(context, 'PIGEON for macOS'),
                delay: 400,
              ),
              const Gap(16),

              // ─── Linux (Coming Soon) ──────────────────────────────
              _buildPlatformCard(
                context: context,
                title: 'Linux',
                subtitle: 'Coming via Snap & Flathub',
                icon: Icons.terminal_rounded, // Alternative to penguin icon
                color: PigeonColors.amber(context),
                isActive: false,
                onTap: () => DevelopmentDialog.show(context, 'PIGEON for Linux'),
                delay: 500,
              ),

              const Gap(40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: PigeonColors.glassFill(context),
            border: Border.all(color: PigeonColors.glassBorder(context)),
            boxShadow: [
              BoxShadow(
                color: PigeonColors.green(context).withValues(alpha: 0.2),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Image.asset('assets/images/pigeon_icon_hq.png', fit: BoxFit.contain),
        ),
        const Gap(20),
        Text(
          'Take PIGEON Everywhere',
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: PigeonColors.textPrimary(context),
          ),
        ),
        const Gap(8),
        Text(
          'Download the official PIGEON™ app to stay connected across all your devices. Your chats sync instantly everywhere.',
          textAlign: TextAlign.center,
          style: GoogleFonts.dmSans(
            fontSize: 14,
            height: 1.5,
            color: PigeonColors.textSecondary(context),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.05);
  }

  Widget _buildPlatformCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isActive,
    required VoidCallback onTap,
    required int delay,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: color.withValues(alpha: 0.25),
                ),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const Gap(16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: PigeonColors.textPrimary(context),
                    ),
                  ),
                  const Gap(4),
                  Text(
                    subtitle,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      color: isActive ? PigeonColors.green(context) : PigeonColors.textTertiary(context),
                    ),
                  ),
                ],
              ),
            ),
            if (isActive)
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: PigeonColors.primaryGradient(context),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(Icons.download_rounded, color: Colors.white, size: 18),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: PigeonColors.textTertiary(context).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'SOON',
                  style: GoogleFonts.dmMono(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: PigeonColors.textSecondary(context),
                    letterSpacing: 1,
                  ),
                ),
              ),
          ],
        ),
      ),
    ).animate(delay: Duration(milliseconds: delay)).fadeIn().slideX(begin: 0.05);
  }

  Future<void> _downloadAndroid(BuildContext context) async {
    final uri = Uri.parse(_androidApkUrl);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch download link.')),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error starting download.')),
      );
    }
  }

  Future<void> _downloadWindows(BuildContext context) async {
    final uri = Uri.parse(_windowsExeUrl);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch download link.')),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error starting download.')),
      );
    }
  }
}
