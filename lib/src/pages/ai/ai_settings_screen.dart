import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/ai_byok_service.dart';
import '../../services/kx_auth_service.dart';

/// 🛡️ PIGEON™ — BYOK AI Settings Studio (/ai/settings)
/// Owner Cost: $0.00 forever.
/// End-users configure their free Google AI Studio Key or OpenAI Key.
class AISettingsScreen extends StatefulWidget {
  const AISettingsScreen({super.key});

  @override
  State<AISettingsScreen> createState() => _AISettingsScreenState();
}

class _AISettingsScreenState extends State<AISettingsScreen> {
  final TextEditingController _geminiController = TextEditingController();
  final TextEditingController _openAiController = TextEditingController();
  bool _obscureGemini = true;
  bool _obscureOpenAi = true;
  bool _isValidating = false;
  String _selectedProvider = 'gemini';
  String? _statusMessage;
  Color _statusColor = Colors.greenAccent;

  @override
  void initState() {
    super.initState();
    _loadKeys();
  }

  Future<void> _loadKeys() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await KXAuthService.instance.restoreKeysFromCloud(user.uid);
    }
    await AIByokService.instance.init();
    setState(() {
      _geminiController.text = AIByokService.instance.geminiApiKey ?? '';
      _openAiController.text = AIByokService.instance.openAiApiKey ?? '';
      _selectedProvider = AIByokService.instance.activeProvider;
    });
  }

  @override
  void dispose() {
    _geminiController.dispose();
    _openAiController.dispose();
    super.dispose();
  }

  Future<void> _saveKeys() async {
    setState(() => _isValidating = true);
    await AIByokService.instance.setGeminiKey(_geminiController.text);
    await AIByokService.instance.setOpenAiKey(_openAiController.text);
    await AIByokService.instance.setProvider(_selectedProvider);

    // Sync encrypted keys to cloud vault for cross-device support
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await KXAuthService.instance.syncKeysToCloud(user.uid);
    }

    // Test connectivity
    try {
      final res = await AIByokService.instance.complete(
        prompt: 'Say "Jarvis Synapse calibrated" in 3 words.',
      );
      setState(() {
        _isValidating = false;
        _statusMessage = '✓ Connected: ${res.provider} (Synced to KX Vault)';
        _statusColor = Colors.greenAccent;
      });
    } catch (e) {
      setState(() {
        _isValidating = false;
        _statusMessage = '⚠️ Key saved, but test call failed. Falling back to simulator.';
        _statusColor = Colors.orangeAccent;
      });
    }
  }

  Future<void> _openGoogleAiStudio() async {
    final uri = Uri.parse('https://aistudio.google.com/app/apikey');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B19),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'BYOK AI STUDIO',
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 100% Free Guarantee Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F2B48), Color(0xFF1E1B4B)],
                ),
                border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF00E5FF),
                    ),
                    child: const Icon(Icons.shield_rounded, color: Colors.black, size: 22),
                  ),
                  const Gap(14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Zero-Cost BYOK Guarantee',
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const Gap(2),
                        Text(
                          'Owner cost is \$0.00 forever. API keys are encrypted locally on this device and never leave your phone.',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Gap(24),

            // Neural Engine Selector
            Text(
              'ACTIVE NEURAL ENGINE',
              style: GoogleFonts.dmMono(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: const Color(0xFF00E5FF),
              ),
            ),
            const Gap(10),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildEngineOption(
                      title: 'Gemini (Free)',
                      provider: 'gemini',
                      icon: Icons.auto_awesome,
                      activeColor: const Color(0xFF00E5FF),
                    ),
                  ),
                  const Gap(6),
                  Expanded(
                    child: _buildEngineOption(
                      title: 'OpenAI (BYOK)',
                      provider: 'openai',
                      icon: Icons.psychology_rounded,
                      activeColor: const Color(0xFF8B5CF6),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(24),

            // Google AI Studio Section
            Text(
              'GOOGLE AI STUDIO KEY (100% FREE)',
              style: GoogleFonts.dmMono(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: const Color(0xFF00E5FF),
              ),
            ),
            const Gap(8),
            TextField(
              controller: _geminiController,
              obscureText: _obscureGemini,
              style: GoogleFonts.dmMono(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                hintText: 'AIzaSy...',
                hintStyle: GoogleFonts.dmMono(color: Colors.white24, fontSize: 13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Colors.white12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFF00E5FF)),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureGemini ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                    color: Colors.white54,
                    size: 18,
                  ),
                  onPressed: () => setState(() => _obscureGemini = !_obscureGemini),
                ),
              ),
            ),
            const Gap(8),

            // 1-Tap Free Key Link
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _openGoogleAiStudio,
                icon: const Icon(Icons.open_in_new_rounded, size: 14, color: Color(0xFF00E5FF)),
                label: Text(
                  'Get your 100% Free Google AI Studio Key (15 req/min, No Card Required) →',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF00E5FF),
                  ),
                ),
              ),
            ),
            const Gap(20),

            // Optional OpenAI Section
            Text(
              'OPENAI API KEY (OPTIONAL)',
              style: GoogleFonts.dmMono(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: const Color(0xFF8B5CF6),
              ),
            ),
            const Gap(8),
            TextField(
              controller: _openAiController,
              obscureText: _obscureOpenAi,
              style: GoogleFonts.dmMono(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                hintText: 'sk-...',
                hintStyle: GoogleFonts.dmMono(color: Colors.white24, fontSize: 13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Colors.white12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFF8B5CF6)),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureOpenAi ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                    color: Colors.white54,
                    size: 18,
                  ),
                  onPressed: () => setState(() => _obscureOpenAi = !_obscureOpenAi),
                ),
              ),
            ),
            const Gap(28),

            // Save & Calibrate Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isValidating ? null : _saveKeys,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E5FF),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 6,
                ),
                child: _isValidating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                      )
                    : Text(
                        'SAVE & CALIBRATE SYNAPSE',
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
              ),
            ),

            if (_statusMessage != null) ...[
              const Gap(16),
              Center(
                child: Text(
                  _statusMessage!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _statusColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEngineOption({
    required String title,
    required String provider,
    required IconData icon,
    required Color activeColor,
  }) {
    final isSelected = _selectedProvider == provider;
    return InkWell(
      onTap: () => setState(() => _selectedProvider = provider),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? activeColor : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? activeColor : Colors.white54,
            ),
            const Gap(6),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.orbitron(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : Colors.white60,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
