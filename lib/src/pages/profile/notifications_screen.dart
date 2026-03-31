import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import '../../services/notification_service.dart';
import '../../widgets/glass/glass_card.dart';

/// PIGEON™ — Notifications Settings Screen (Theme-Aware)
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _isEnabled = false;
  bool _isLoading = true;
  bool _isSendingTest = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    try {
      final service = ref.read(notificationServiceProvider);
      await service.init();
      final granted = await service.isPermissionGranted();
      if (mounted) {
        setState(() {
          _isEnabled = granted;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isEnabled = false;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleNotifications(bool value) async {
    if (value) {
      final service = ref.read(notificationServiceProvider);
      final granted = await service.requestPermission();
      if (mounted) {
        setState(() => _isEnabled = granted);
        if (!granted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Permission denied. Please enable notifications in your system settings.'),
              backgroundColor: PigeonColors.amber(context),
            ),
          );
        }
      }
    } else {
      // User turned off — just set visual state; system permission can't be revoked programmatically
      setState(() => _isEnabled = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('To fully disable notifications, go to your system settings.'),
            backgroundColor: PigeonColors.textSecondary(context),
          ),
        );
      }
    }
  }

  Future<void> _sendTestNotification() async {
    if (_isSendingTest) return;
    setState(() => _isSendingTest = true);

    try {
      final service = ref.read(notificationServiceProvider);
      await service.init();
      await service.showNotification(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: '🕊️ PIGEON Test',
        body: 'Notifications are working correctly!',
        payload: 'test',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Test notification sent!'),
            backgroundColor: PigeonColors.green(context),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send test: $e'),
            backgroundColor: PigeonColors.red(context),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSendingTest = false);
    }
  }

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
          'NOTIFICATIONS',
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
              PigeonColors.amber(context).withValues(alpha: dark ? 0.06 : 0.10),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Status Card
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (_isEnabled
                                      ? PigeonColors.green(context)
                                      : PigeonColors.red(context))
                                  .withValues(alpha: 0.12),
                            ),
                            child: Icon(
                              _isEnabled
                                  ? Icons.notifications_active_rounded
                                  : Icons.notifications_off_rounded,
                              color: _isEnabled
                                  ? PigeonColors.green(context)
                                  : PigeonColors.red(context),
                              size: 28,
                            ),
                          ),
                          const Gap(16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isEnabled ? 'Notifications Enabled' : 'Notifications Disabled',
                                  style: GoogleFonts.outfit(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: PigeonColors.textPrimary(context),
                                  ),
                                ),
                                const Gap(4),
                                Text(
                                  _isEnabled
                                      ? 'You\'ll receive alerts for new messages.'
                                      : 'Enable to receive message alerts.',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13,
                                    color: PigeonColors.textSecondary(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: _isEnabled,
                            onChanged: _toggleNotifications,
                            activeColor: PigeonColors.green(context),
                          ),
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: 0.05),

                    const Gap(24),

                    // Test Notification
                    Text(
                      'DIAGNOSTICS',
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
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12),
                          ),
                          child: _isSendingTest
                              ? Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: PigeonColors.primaryBlue(context),
                                  ),
                                )
                              : Icon(Icons.notifications_active_outlined,
                                  color: PigeonColors.primaryBlue(context), size: 22),
                        ),
                        title: Text(
                          'Send Test Notification',
                          style: GoogleFonts.dmSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: PigeonColors.textPrimary(context),
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Verify notifications are working correctly',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: PigeonColors.textSecondary(context),
                            ),
                          ),
                        ),
                        trailing: Icon(Icons.send_rounded,
                            color: PigeonColors.primaryBlue(context), size: 18),
                        onTap: _isEnabled ? _sendTestNotification : null,
                      ),
                    ).animate(delay: 100.ms).fadeIn(),

                    const Gap(24),

                    // Platform Info
                    Text(
                      'INFORMATION',
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: PigeonColors.textTertiary(context),
                        letterSpacing: 1.5,
                      ),
                    ),
                    const Gap(12),

                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info_outline_rounded,
                                  color: PigeonColors.textTertiary(context), size: 18),
                              const Gap(8),
                              Expanded(
                                child: Text(
                                  kIsWeb
                                      ? 'Web notifications require browser permission. Check your browser settings if notifications aren\'t appearing.'
                                      : 'If notifications aren\'t working, check your device\'s notification settings for PIGEON.',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13,
                                    color: PigeonColors.textSecondary(context),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Gap(12),
                          Row(
                            children: [
                              Icon(Icons.lightbulb_outline_rounded,
                                  color: PigeonColors.amber(context), size: 18),
                              const Gap(8),
                              Expanded(
                                child: Text(
                                  'PIGEON uses local notifications. Cloud-based push notifications will be available in a future update.',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13,
                                    color: PigeonColors.textSecondary(context),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ).animate(delay: 200.ms).fadeIn(),

                    const Gap(80),
                  ],
                ),
        ),
      ),
    );
  }
}
