import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../models/ai_models.dart';
import '../../services/mock_data.dart';
import '../../services/ai_byok_service.dart';
import '../../widgets/ai/jarvis_dual_brain_widget.dart';
import '../../widgets/ai/omni_lens_card.dart';

/// PIGEON™ — JARVIS AI Home Screen & Cyberpunk Command Deck
/// Powered by Jarvis Dual-Brain Synapse™ & Zero-Cost BYOK Engine
class AIHomeScreen extends StatefulWidget {
  const AIHomeScreen({super.key});

  @override
  State<AIHomeScreen> createState() => _AIHomeScreenState();
}

class _AIHomeScreenState extends State<AIHomeScreen> {
  final TextEditingController _promptController = TextEditingController();
  String _activeHemisphere = 'idle';
  bool _isThinking = false;
  List<AIMessage> _activeMessages = [];

  @override
  void initState() {
    super.initState();
    AIByokService.instance.init();
    _activeMessages = List.from(MockData.aiThreads.first.messages);
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _sendPrompt(String text) async {
    final query = text.trim();
    if (query.isEmpty) return;

    _promptController.clear();
    final userMsg = AIMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: 'user',
      content: query,
      timestamp: DateTime.now(),
    );

    setState(() {
      _activeMessages.insert(0, userMsg);
      _isThinking = true;
      _activeHemisphere = AIByokService.instance.detectCognitiveHemisphere(query);
    });

    try {
      final res = await AIByokService.instance.complete(prompt: query);
      final assistantMsg = AIMessage(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        role: 'assistant',
        content: res.text,
        timestamp: DateTime.now(),
        provider: res.provider,
      );
      if (mounted) {
        setState(() {
          _activeMessages.insert(0, assistantMsg);
          _isThinking = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isThinking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B1A),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF070B1A),
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.3,
            colors: [
              Color(0x2500E5FF),
              Color(0x158B5CF6),
              Color(0xFF070B1A),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Watermark Logo
            Positioned.fill(
              child: Center(
                child: Opacity(
                  opacity: 0.05,
                  child: Image.asset(
                    'assets/images/jarvis_icon_transparent.png',
                    width: 320,
                    height: 320,
                  ),
                ),
              ),
            ),
            CustomScrollView(
              slivers: [
                // ─── Cyberpunk HUD App Bar ─────────
                SliverAppBar(
                  floating: true,
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  toolbarHeight: 65,
                  title: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E5FF).withValues(alpha: 0.35),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/jarvis_icon_transparent.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const Gap(12),
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [Color(0xFF00E5FF), Color(0xFF8B5CF6)],
                        ).createShader(bounds),
                        child: Text(
                          'JARVIS™ 2.0',
                          style: GoogleFonts.outfit(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      tooltip: 'Omni-Lens Briefing',
                      onPressed: () {
                        _sendPrompt('Generate an executive briefing catch-up summary of today');
                      },
                      icon: const Icon(Icons.radar_rounded, color: Color(0xFF00E5FF)),
                    ),
                    IconButton(
                      tooltip: 'BYOK AI Studio Settings',
                      onPressed: () => context.push('/ai/settings'),
                      icon: const Icon(Icons.settings_suggest_rounded, color: Colors.white70),
                    ),
                  ],
                ),

                // ─── 🧠 Jarvis Dual-Brain Synapse™ Widget ─
                SliverToBoxAdapter(
                  child: JarvisDualBrainWidget(
                    activeHemisphere: _activeHemisphere,
                    isThinking: _isThinking,
                    onTap: () => context.push('/ai/settings'),
                  ),
                ),

                // ─── Suggested Prompts Chips ──────────
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 44,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: MockData.suggestedPrompts.length,
                      itemBuilder: (context, index) {
                        final p = MockData.suggestedPrompts[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            label: Text(
                              p,
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF00E5FF),
                              ),
                            ),
                            onPressed: () => _sendPrompt(p),
                            backgroundColor: const Color(0xFF00E5FF).withValues(alpha: 0.1),
                            side: BorderSide(
                              color: const Color(0xFF00E5FF).withValues(alpha: 0.3),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // ─── Omni-Lens Radar Demonstration Card ─
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: OmniLensCard(
                      title: 'Omni-Lens Context Radar™ Active',
                      type: 'summary',
                      items: const [
                        'Zero-Cost BYOK Engine encrypted on device storage (\$0.00 owner cost)',
                        'Jarvis Dual-Brain Synapse™ calibrated with Quantum Cyan & Neural Violet',
                        'Ghostwriter Cyber-Pill™ active across all chat compose bars',
                      ],
                    ),
                  ),
                ),

                // ─── Live Neural Dialogue Stream ─────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                    child: Text(
                      'NEURAL DIALOGUE STREAM',
                      style: GoogleFonts.dmMono(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: Colors.white38,
                      ),
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final msg = _activeMessages[index];
                        final isUser = msg.isUser;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isUser
                                ? const Color(0xFF1E293B).withValues(alpha: 0.6)
                                : const Color(0xFF0D152A).withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isUser
                                  ? Colors.white12
                                  : const Color(0xFF00E5FF).withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        isUser ? Icons.person_rounded : Icons.auto_awesome,
                                        size: 14,
                                        color: isUser
                                            ? const Color(0xFF38BDF8)
                                            : const Color(0xFF00E5FF),
                                      ),
                                      const Gap(6),
                                      Text(
                                        isUser ? 'YOU' : 'JARVIS CORE',
                                        style: GoogleFonts.dmMono(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.0,
                                          color: isUser
                                              ? const Color(0xFF38BDF8)
                                              : const Color(0xFF00E5FF),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (msg.provider != null)
                                    Text(
                                      msg.provider!,
                                      style: GoogleFonts.dmMono(
                                        fontSize: 9,
                                        color: Colors.white38,
                                      ),
                                    ),
                                ],
                              ),
                              const Gap(8),
                              Text(
                                msg.content,
                                style: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  color: Colors.white,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      childCount: _activeMessages.length,
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: Gap(120)),
              ],
            ),

            // Floating Cyberpunk Command Input Bar
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E162B).withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFF00E5FF).withValues(alpha: 0.5),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E5FF).withValues(alpha: 0.25),
                      blurRadius: 18,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _promptController,
                        style: GoogleFonts.dmSans(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Transmit query to Jarvis...',
                          hintStyle: GoogleFonts.dmSans(color: Colors.white38, fontSize: 13),
                          border: InputBorder.none,
                        ),
                        onSubmitted: _sendPrompt,
                      ),
                    ),
                    IconButton(
                      icon: _isThinking
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF00E5FF),
                              ),
                            )
                          : const Icon(Icons.send_rounded, color: Color(0xFF00E5FF)),
                      onPressed: () => _sendPrompt(_promptController.text),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
