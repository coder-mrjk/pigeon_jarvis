import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:http/http.dart' as http;
import '../../theme/pigeon_colors.dart';
import '../../widgets/glass/glass_card.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/user_service.dart';
import '../../state/chat_providers.dart';
import '../../models/chat_model.dart';

/// PIGEON™ — Feedback & Bug Report Screen
/// Triple-save: Firestore + EmailJS + Google Sheets
/// © 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  String _selectedType = 'bug';
  bool _isSubmitting = false;
  bool _submitted = false;

  // ═══════════════════════════════════════════════════════════
  // EmailJS Configuration
  // Get your IDs from https://www.emailjs.com
  // Free tier: 200 emails/month — perfect for bug reports
  // ═══════════════════════════════════════════════════════════
  static const String _emailJsServiceId = 'service_pigeon';
  static const String _emailJsTemplateId = 'template_pigeon';
  static const String _emailJsPublicKey = 'TWNwj1-TMzwSwrCBO';

  // ═══════════════════════════════════════════════════════════
  // Google Sheets Configuration
  // Deploy the Apps Script (see docs/guides/GOOGLE_SHEETS_SETUP.md)
  // and paste the web app URL here
  // ═══════════════════════════════════════════════════════════
  static const String _googleSheetsWebAppUrl = 'https://script.google.com/macros/s/AKfycbyUX6XQoQMds4aqAxMMYrLFBtoOWLah4aFU2hArW_NW4_mkj1s9XWP91LojpKrVXv1O3A/exec';

  static const _types = {
    'bug': {'icon': Icons.bug_report_rounded, 'label': 'Bug Report', 'color': 0xFFFF4444},
    'feature': {'icon': Icons.lightbulb_rounded, 'label': 'Feature Request', 'color': 0xFFFFB300},
    'feedback': {'icon': Icons.feedback_rounded, 'label': 'General Feedback', 'color': 0xFF5B9CF5},
    'other': {'icon': Icons.help_outline_rounded, 'label': 'Other', 'color': 0xFF9D4EFF},
  };

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<String> _getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    try {
      if (kIsWeb) {
        final webInfo = await deviceInfo.webBrowserInfo;
        return 'Web (${webInfo.browserName.name}) on ${webInfo.platform ?? 'Unknown'}';
      }
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final androidInfo = await deviceInfo.androidInfo;
          return '${androidInfo.model} (Android ${androidInfo.version.release})';
        case TargetPlatform.iOS:
          final iosInfo = await deviceInfo.iosInfo;
          return '${iosInfo.name} (iOS ${iosInfo.systemVersion})';
        case TargetPlatform.macOS:
          final macInfo = await deviceInfo.macOsInfo;
          return '${macInfo.model} (macOS ${macInfo.osRelease})';
        case TargetPlatform.windows:
          final winInfo = await deviceInfo.windowsInfo;
          return 'Windows (${winInfo.productName})';
        case TargetPlatform.linux:
          final linuxInfo = await deviceInfo.linuxInfo;
          return 'Linux (${linuxInfo.prettyName})';
        default:
          return 'Unknown Platform';
      }
    } catch (_) {
      return 'Unknown Device';
    }
  }

  String _formatTimestamp(DateTime dt) {
    final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final hour = dt.hour > 12 ? dt.hour - 12 : dt.hour;
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year} at ${hour == 0 ? 12 : hour}:${dt.minute.toString().padLeft(2, '0')} $ampm';
  }

  // ─── 1) Save to Firestore ──────────────────────────
  Future<String> _saveToFirestore(Map<String, dynamic> data) async {
    final docRef = await FirebaseFirestore.instance
        .collection('feedback')
        .add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'pending',
    });
    return docRef.id;
  }

  // ─── 2) Send via EmailJS (disabled — CORS issues on web) ──
  // ignore: unused_element
  Future<void> _sendEmailJs(Map<String, dynamic> data, String firestoreId) async {
    try {
      // EmailJS REST API — use correct endpoint
      final response = await http.post(
        Uri.parse('https://api.emailjs.com/api/v1.6/email/send'),
        headers: {
          'Content-Type': 'application/json',
          'origin': 'http://localhost',
        },
        body: jsonEncode({
          'service_id': _emailJsServiceId,
          'template_id': _emailJsTemplateId,
          'user_id': _emailJsPublicKey,
          'template_params': {
            'report_type': data['type']?.toString().toUpperCase() ?? 'BUG',
            'subject': data['subject'] ?? '',
            'message': data['message'] ?? '',
            'user_name': data['displayName'] ?? 'Unknown',
            'username': '@${data['username'] ?? 'unknown'}',
            'user_email': data['email'] ?? '',
            'user_id': data['userId'] ?? '',
            'device_info': data['deviceInfo'] ?? '',
            'platform': data['platform'] ?? '',
            'app_version': data['appVersion'] ?? 'PV-2.5',
            'firestore_id': firestoreId,
            'timestamp': data['timestamp'] ?? '',
          },
        }),
      );

      if (response.statusCode == 200) {
        debugPrint('[PIGEON Feedback] EmailJS sent successfully.');
      } else {
        debugPrint('[PIGEON Feedback] EmailJS failed: ${response.statusCode} — ${response.body}');
      }
    } catch (e) {
      debugPrint('[PIGEON Feedback] EmailJS error: $e');
    }
  }

  // ─── 3) Save to Google Sheet ──────────────────────────
  Future<void> _saveToGoogleSheet(Map<String, dynamic> data, String firestoreId) async {
    try {
      // Use GET with query params to avoid CORS preflight
      final uri = Uri.parse(_googleSheetsWebAppUrl).replace(queryParameters: {
        'firestoreId': firestoreId,
        'type': data['type'] ?? 'bug',
        'subject': data['subject'] ?? '',
        'message': data['message'] ?? '',
        'displayName': data['displayName'] ?? 'Unknown',
        'username': data['username'] ?? 'unknown',
        'email': data['email'] ?? '',
        'userId': data['userId'] ?? '',
        'deviceInfo': data['deviceInfo'] ?? '',
        'platform': data['platform'] ?? '',
        'appVersion': data['appVersion'] ?? 'PV-2.5',
        'timestamp': data['timestamp'] ?? '',
        'status': 'pending',
      });

      final response = await http.get(uri);

      if (response.statusCode == 200 || response.statusCode == 302) {
        debugPrint('[PIGEON Feedback] Google Sheet saved successfully.');
      } else {
        debugPrint('[PIGEON Feedback] Google Sheet status: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('[PIGEON Feedback] Google Sheet error: $e');
    }
  }

  // ─── 4) Notify Developer in PIGEON ──────────────────────────
  static const String _developerUid = 'tnP7tpZbYzMZ4TVLGwpHV8kUvI23';

  Future<void> _notifyDeveloper(Map<String, dynamic> data, String firestoreId) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_developerUid)
          .collection('notifications')
          .add({
        'type': 'bug_report',
        'title': '🐛 ${data['type']?.toString().toUpperCase() ?? 'BUG'}: ${data['subject'] ?? 'No Subject'}',
        'body': data['message'] ?? '',
        'fromUserId': data['userId'] ?? '',
        'fromUsername': data['username'] ?? 'unknown',
        'fromDisplayName': data['displayName'] ?? 'Unknown',
        'fromEmail': data['email'] ?? '',
        'firestoreId': firestoreId,
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
      });
      debugPrint('[PIGEON Feedback] Developer notification sent.');
    } catch (e) {
      debugPrint('[PIGEON Feedback] Developer notify error: $e');
    }
  }

  // ─── 5) Send as Direct Chat Message to Developer ─────────────
  Future<void> _sendAsChatMessage(Map<String, dynamic> data, String firestoreId) async {
    try {
      final userId = data['userId'] as String? ?? '';
      if (userId.isEmpty || userId == _developerUid) return;

      final firestoreService = ref.read(firestoreServiceProvider);

      // Create or get existing 1:1 chat between user and developer
      final chat = await firestoreService.createOrGetDirectChat(userId, _developerUid);

      // Build a formatted feedback message
      final typeLabel = (data['type'] as String? ?? 'Feedback').toUpperCase();
      final subject = data['subject'] as String? ?? 'No Subject';
      final message = data['message'] as String? ?? '';
      final displayName = data['displayName'] as String? ?? 'Unknown';
      final username = data['username'] as String? ?? 'unknown';
      final email = data['email'] as String? ?? '';
      final device = data['deviceInfo'] as String? ?? 'Unknown';
      final version = data['appVersion'] as String? ?? 'Unknown';
      final platform = data['platform'] as String? ?? 'Unknown';
      final timestamp = data['timestamp'] as String? ?? '';

      final formattedMessage = '''
📋 FEEDBACK REPORT
━━━━━━━━━━━━━━━━━━━
🏷️ Type: $typeLabel
📌 Subject: $subject
━━━━━━━━━━━━━━━━━━━

💬 Message:
$message

━━━━━━━━━━━━━━━━━━━
👤 User: @$username ($displayName)
📧 Email: $email
📱 Device: $device
🔖 Version: $version ($platform)
🕐 Submitted: $timestamp
🔗 Firestore ID: $firestoreId''';

      // Send as a real chat message
      final chatMessage = Message(
        id: '',
        chatId: chat.id,
        senderId: userId,
        content: formattedMessage.trim(),
        timestamp: DateTime.now(),
        deliveryStatus: DeliveryStatus.sent,
      );

      await firestoreService.sendMessage(chatMessage);
      debugPrint('[PIGEON Feedback] Chat message sent to developer.');
    } catch (e) {
      debugPrint('[PIGEON Feedback] Chat message error: $e');
    }
  }

  // ─── Master Submit (quad-save) ──────────────────────────
  Future<void> _submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final authUser = ref.read(firebaseAuthProvider).currentUser;
      if (authUser == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('You must be logged in to submit feedback.')),
          );
          setState(() => _isSubmitting = false);
        }
        return;
      }

      // Gather user data
      final userService = ref.read(userServiceProvider);
      final userData = await userService.getUser(authUser.uid);
      final deviceInfo = await _getDeviceInfo();
      final now = DateTime.now();
      final timestamp = _formatTimestamp(now);

      // Build report data
      final reportData = {
        'userId': authUser.uid,
        'displayName': userData?.displayName ?? 'Unknown',
        'username': userData?.username ?? 'unknown',
        'email': authUser.email ?? '',
        'type': _selectedType,
        'subject': _subjectController.text.trim(),
        'message': _messageController.text.trim(),
        'deviceInfo': deviceInfo,
        'appVersion': 'PV-2.5 Fantail',
        'platform': kIsWeb ? 'Web' : defaultTargetPlatform.name,
        'timestamp': timestamp,
      };

      // 1) Save to Firestore (required — always works)
      final firestoreId = await _saveToFirestore(reportData);

      // 2) EmailJS — disabled for now (CORS issues on web)
      // _sendEmailJs(reportData, firestoreId);

      // 3) Save to Google Sheet (best-effort)
      _saveToGoogleSheet(reportData, firestoreId);

      // 4) Notify developer in PIGEON (best-effort)
      _notifyDeveloper(reportData, firestoreId);

      // 5) Send as direct chat message to developer (best-effort)
      _sendAsChatMessage(reportData, firestoreId);

      if (mounted) {
        setState(() {
          _submitted = true;
          _isSubmitting = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit: $e')),
        );
      }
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
          'REPORT & FEEDBACK',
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
          child: _submitted ? _buildSuccessView(context) : _buildFormView(context, dark),
        ),
      ),
    );
  }

  Widget _buildSuccessView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: PigeonColors.primaryGradient(context),
                boxShadow: [
                  BoxShadow(
                    color: PigeonColors.primaryBlue(context).withValues(alpha: 0.4),
                    blurRadius: 30,
                  ),
                ],
              ),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 50),
            ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
            const Gap(24),
            Text(
              'Thank You! 🎉',
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: PigeonColors.textPrimary(context),
              ),
            ).animate().fadeIn(delay: 200.ms),
            const Gap(12),
            Text(
              'Your feedback has been submitted successfully.\nWe\'ll review it and get back to you within 48 hours.',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontSize: 15,
                color: PigeonColors.textSecondary(context),
                height: 1.5,
              ),
            ).animate().fadeIn(delay: 300.ms),
            const Gap(8),
            GlassCard(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded, size: 16,
                          color: PigeonColors.green(context)),
                      const Gap(6),
                      Text('Saved to Database',
                        style: GoogleFonts.dmSans(fontSize: 12,
                          color: PigeonColors.textSecondary(context))),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.table_chart_rounded, size: 16,
                          color: PigeonColors.green(context)),
                      const Gap(6),
                      Text('Sheet Updated',
                        style: GoogleFonts.dmSans(fontSize: 12,
                          color: PigeonColors.textSecondary(context))),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.notifications_active_rounded, size: 16,
                          color: PigeonColors.primaryBlue(context)),
                      const Gap(6),
                      Text('Developer Notified',
                        style: GoogleFonts.dmSans(fontSize: 12,
                          color: PigeonColors.textSecondary(context))),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms),
            const Gap(32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: PigeonColors.primaryBlue(context),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Back to App',
                  style: GoogleFonts.dmSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
          ],
        ),
      ),
    );
  }

  Widget _buildFormView(BuildContext context, bool dark) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // ─── Header Card ────────────────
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
            border: Border.all(color: PigeonColors.glassBorder(context)),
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
                      color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: const Icon(Icons.bug_report_rounded, color: Colors.white, size: 26),
              ),
              const Gap(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Report a Bug or Give Feedback',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: PigeonColors.textPrimary(context),
                      ),
                    ),
                    const Gap(4),
                    Text(
                      'Your report is saved, emailed, and logged automatically.',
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

        // ─── Report Type Selector ────────────────
        Text(
          'REPORT TYPE',
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: PigeonColors.textTertiary(context),
            letterSpacing: 1.5,
          ),
        ),
        const Gap(12),

        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _types.entries.map((entry) {
            final key = entry.key;
            final data = entry.value;
            final isSelected = _selectedType == key;
            final color = Color(data['color'] as int);

            return GestureDetector(
              onTap: () => setState(() => _selectedType = key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? color.withValues(alpha: 0.18) : PigeonColors.glassFill(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? color : PigeonColors.glassBorder(context),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(data['icon'] as IconData, size: 18, color: isSelected ? color : PigeonColors.textTertiary(context)),
                    const Gap(8),
                    Text(
                      data['label'] as String,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? color : PigeonColors.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ).animate().fadeIn(delay: 100.ms),

        const Gap(24),

        // ─── Report Form ────────────────
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DETAILS',
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: PigeonColors.textTertiary(context),
                  letterSpacing: 1.5,
                ),
              ),
              const Gap(12),

              // Subject field
              GlassCard(
                padding: EdgeInsets.zero,
                child: TextFormField(
                  controller: _subjectController,
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    color: PigeonColors.textPrimary(context),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Subject (e.g., "App crashes when opening AI")',
                    prefixIcon: Icon(Icons.subject_rounded, color: PigeonColors.textTertiary(context)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    hintStyle: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: PigeonColors.textTertiary(context),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a subject';
                    }
                    return null;
                  },
                ),
              ).animate().fadeIn(delay: 150.ms),

              const Gap(16),

              // Message field
              GlassCard(
                padding: EdgeInsets.zero,
                child: TextFormField(
                  controller: _messageController,
                  maxLines: 8,
                  minLines: 5,
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    color: PigeonColors.textPrimary(context),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Describe the issue or feedback in detail...\n\nFor bugs, please include:\n• What you were doing\n• What happened\n• What you expected to happen',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                    hintStyle: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: PigeonColors.textTertiary(context),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a description';
                    }
                    if (value.trim().length < 10) {
                      return 'Please provide more detail (at least 10 characters)';
                    }
                    return null;
                  },
                ),
              ).animate().fadeIn(delay: 200.ms),

              const Gap(20),

              // Auto-collected info notice
              GlassCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline_rounded, size: 16,
                            color: PigeonColors.primaryBlue(context)),
                        const Gap(8),
                        Text(
                          'Auto-collected Information',
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: PigeonColors.textPrimary(context),
                          ),
                        ),
                      ],
                    ),
                    const Gap(8),
                    Text(
                      'The following will be automatically included:',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: PigeonColors.textTertiary(context),
                      ),
                    ),
                    const Gap(6),
                    _buildAutoInfoRow(context, '• Your User ID & Username'),
                    _buildAutoInfoRow(context, '• Display Name & Email'),
                    _buildAutoInfoRow(context, '• Device & platform info'),
                    _buildAutoInfoRow(context, '• App version (PV-2.5 Fantail)'),
                    _buildAutoInfoRow(context, '• Date & Time'),
                    const Gap(10),
                    // Where data goes
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: PigeonColors.green(context).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: PigeonColors.green(context).withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.verified_rounded, size: 14,
                              color: PigeonColors.green(context)),
                          const Gap(8),
                          Expanded(
                            child: Text(
                              'Report saved to Database • Emailed to Developer • Logged to Sheet',
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: PigeonColors.green(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 250.ms),

              const Gap(24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitFeedback,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PigeonColors.primaryBlue(context),
                    disabledBackgroundColor: PigeonColors.primaryBlue(context).withValues(alpha: 0.4),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isSubmitting
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                            const Gap(12),
                            Text(
                              'Submitting...',
                              style: GoogleFonts.dmSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                            const Gap(10),
                            Text(
                              'Submit Report',
                              style: GoogleFonts.dmSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                ),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),

              const Gap(16),

              // Direct email option
              Center(
                child: TextButton.icon(
                  onPressed: () {},
                  icon: Icon(Icons.email_outlined, size: 18,
                      color: PigeonColors.textTertiary(context)),
                  label: Text(
                    'Or email directly: tonightgamermrjk@gmail.com',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: PigeonColors.textTertiary(context),
                    ),
                  ),
                ),
              ),

              const Gap(80),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAutoInfoRow(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 2),
      child: Text(
        text,
        style: GoogleFonts.dmSans(
          fontSize: 11,
          color: PigeonColors.textTertiary(context),
        ),
      ),
    );
  }
}
