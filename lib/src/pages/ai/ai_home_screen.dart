import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../models/ai_models.dart';
import '../../services/mock_data.dart';
import '../../services/ai_byok_service.dart';
import '../../widgets/ai/jarvis_dual_brain_widget.dart';
import '../../widgets/ai/jarvis_logo_widget.dart';
import '../../widgets/ai/multiverse_warp_portal_screen.dart';

/// PIGEON™ — JARVIS AI Command Deck (De-cluttered v2)
/// Clean, spacious cyberpunk HUD with neon glow accents.
/// Removed wordy labels and excessive demo cards for a production-ready UI.
class AIHomeScreen extends StatefulWidget {
  const AIHomeScreen({super.key});

  @override
  State<AIHomeScreen> createState() => _AIHomeScreenState();
}

class _AIHomeScreenState extends State<AIHomeScreen>
    with TickerProviderStateMixin {
  final TextEditingController _promptController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _activeHemisphere = 'idle';
  bool _isThinking = false;
  List<AIMessage> _activeMessages = [];
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    AIByokService.instance.ensureInitialized().then((_) {
      if (mounted) setState(() {});
    });
    _activeMessages = List.from(MockData.aiThreads.first.messages);
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _promptController.dispose();
    _scrollController.dispose();
    _glowController.dispose();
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
      _activeHemisphere =
          AIByokService.instance.detectCognitiveHemisphere(query);
    });

    try {
      // Build conversation history for context (strictly prior messages, skip index 0)
      final history = _activeMessages
          .skip(1)
          .take(8)
          .toList()
          .reversed
          .map((m) => {'role': m.role, 'content': m.content})
          .toList();

      final res = await AIByokService.instance.complete(
        prompt: query,
        conversationHistory: history,
      );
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
          _activeMessages.insert(
            0,
            AIMessage(
              id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
              role: 'assistant',
              content: '⚠️ Neural link error: $e',
              timestamp: DateTime.now(),
              provider: 'Error',
            ),
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF070B1A),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.5,
            colors: [
              Color(0x2000E5FF),
              Color(0x108B5CF6),
              Color(0xFF070B1A),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Subtle watermark
            Positioned.fill(
              child: Center(
                child: Opacity(
                  opacity: 0.05,
                  child: const JarvisLogoWidget(
                    size: 260,
                    isAnimated: false,
                    isGlowing: false,
                  ),
                ),
              ),
            ),

            // Main content
            CustomScrollView(
              controller: _scrollController,
              slivers: [
                // ─── Minimal HUD App Bar ─────
                SliverAppBar(
                  floating: true,
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  toolbarHeight: 60,
                  title: Row(
                    children: [
                      // Animated glow ring around JARVIS icon
                      AnimatedBuilder(
                        animation: _glowController,
                        builder: (context, child) => Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00E5FF).withValues(
                                  alpha: 0.2 + _glowController.value * 0.25,
                                ),
                                blurRadius: 12 + _glowController.value * 6,
                              ),
                            ],
                          ),
                          child: const JarvisLogoWidget(
                            size: 36,
                            isAnimated: true,
                            isGlowing: true,
                          ),
                        ),
                      ),
                      const Gap(12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) =>
                                const LinearGradient(
                              colors: [
                                Color(0xFF00E5FF),
                                Color(0xFF8B5CF6),
                              ],
                            ).createShader(bounds),
                            child: Text(
                              'JARVIS™',
                              style: GoogleFonts.outfit(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            _isThinking
                                ? 'Processing...'
                                : AIByokService.instance.hasActiveKey
                                    ? 'Neural Link Active'
                                    : 'Offline Mode',
                            style: GoogleFonts.dmMono(
                              fontSize: 9,
                              color: _isThinking
                                  ? const Color(0xFFF59E0B)
                                  : AIByokService.instance.hasActiveKey
                                      ? const Color(0xFF00E5FF)
                                      : Colors.white38,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  actions: [
                    // Multiverse Warp Portal Replay
                    IconButton(
                      tooltip: 'Multiverse Warp Portal',
                      onPressed: () {
                        MultiverseWarpPortalScreen.hasWarpedThisSession = false;
                        context.push('/multiverse-warp');
                      },
                      icon: const Icon(
                        Icons.all_inclusive_rounded,
                        color: Color(0xFF00E5FF),
                        size: 22,
                      ),
                    ),
                    // Quick briefing button
                    IconButton(
                      tooltip: 'Catch Me Up',
                      onPressed: () => _sendPrompt(
                        'Give me a quick executive briefing of key updates today',
                      ),
                      icon: const Icon(
                        Icons.radar_rounded,
                        color: Color(0xFF8B5CF6),
                        size: 22,
                      ),
                    ),
                    // Settings
                    IconButton(
                      tooltip: 'AI Settings',
                      onPressed: () => context.push('/ai/settings'),
                      icon: Icon(
                        Icons.tune_rounded,
                        color: Colors.white.withValues(alpha: 0.6),
                        size: 22,
                      ),
                    ),
                  ],
                ),

                // ─── Dual-Brain Synapse™ (compact) ─────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: JarvisDualBrainWidget(
                      activeHemisphere: _activeHemisphere,
                      isThinking: _isThinking,
                      onTap: () => context.push('/ai/settings'),
                    ),
                  ),
                ),

                // ─── Quick Action Chips ─────
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        for (final p in MockData.suggestedPrompts.take(6))
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              label: Text(
                                p,
                                style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF00E5FF),
                                ),
                              ),
                              onPressed: () => _sendPrompt(p),
                              backgroundColor: const Color(0xFF00E5FF)
                                  .withValues(alpha: 0.08),
                              side: BorderSide(
                                color: const Color(0xFF00E5FF)
                                    .withValues(alpha: 0.2),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: Gap(12)),

                // ─── Chat Stream ─────
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        // Thinking indicator
                        if (_isThinking && index == 0) {
                          return _buildThinkingBubble();
                        }

                        final msgIndex =
                            _isThinking ? index - 1 : index;
                        if (msgIndex < 0 ||
                            msgIndex >= _activeMessages.length) {
                          return null;
                        }

                        final msg = _activeMessages[msgIndex];
                        return _buildMessageBubble(msg);
                      },
                      childCount: _activeMessages.length +
                          (_isThinking ? 1 : 0),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Gap(100 + bottomPadding),
                ),
              ],
            ),

            // ─── Floating Command Input ─────
            Positioned(
              left: 16,
              right: 16,
              bottom: 16 + bottomPadding,
              child: _buildCommandInput(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThinkingBubble() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D152A).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF00E5FF).withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 1.5,
              color: const Color(0xFF00E5FF).withValues(alpha: 0.7),
            ),
          ),
          const Gap(12),
          Text(
            'JARVIS is thinking...',
            style: GoogleFonts.dmMono(
              fontSize: 12,
              color: const Color(0xFF00E5FF).withValues(alpha: 0.7),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(AIMessage msg) {
    final isUser = msg.isUser;
    final isError = msg.provider == 'Error';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isUser
            ? const Color(0xFF1A2332).withValues(alpha: 0.7)
            : isError
                ? const Color(0xFF2D1515).withValues(alpha: 0.7)
                : const Color(0xFF0D152A).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUser
              ? Colors.white.withValues(alpha: 0.08)
              : isError
                  ? const Color(0xFFEF4444).withValues(alpha: 0.3)
                  : const Color(0xFF00E5FF).withValues(alpha: 0.15),
        ),
        boxShadow: !isUser
            ? [
                BoxShadow(
                  color: isError
                      ? const Color(0xFFEF4444).withValues(alpha: 0.05)
                      : const Color(0xFF00E5FF).withValues(alpha: 0.05),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row — minimal
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isUser
                        ? Icons.person_rounded
                        : isError
                            ? Icons.warning_amber_rounded
                            : Icons.auto_awesome,
                    size: 13,
                    color: isUser
                        ? const Color(0xFF38BDF8)
                        : isError
                            ? const Color(0xFFEF4444)
                            : const Color(0xFF00E5FF),
                  ),
                  const Gap(6),
                  Text(
                    isUser ? 'You' : 'JARVIS',
                    style: GoogleFonts.dmMono(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: isUser
                          ? const Color(0xFF38BDF8)
                          : isError
                              ? const Color(0xFFEF4444)
                              : const Color(0xFF00E5FF),
                    ),
                  ),
                ],
              ),
              if (msg.provider != null && !isError)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E5FF).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    msg.provider!,
                    style: GoogleFonts.dmMono(
                      fontSize: 8,
                      color: Colors.white30,
                    ),
                  ),
                ),
            ],
          ),
          const Gap(8),
          // Message content
          SelectableText(
            msg.content,
            style: GoogleFonts.dmSans(
              fontSize: 13.5,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommandInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF0E162B).withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: _isThinking
              ? const Color(0xFFF59E0B).withValues(alpha: 0.4)
              : const Color(0xFF00E5FF).withValues(alpha: 0.35),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _isThinking
                ? const Color(0xFFF59E0B).withValues(alpha: 0.15)
                : const Color(0xFF00E5FF).withValues(alpha: 0.15),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        children: [
          // Hemisphere indicator dot
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _activeHemisphere == 'analytical'
                  ? const Color(0xFF8B5CF6)
                  : _activeHemisphere == 'creative'
                      ? const Color(0xFF00E5FF)
                      : Colors.white24,
              boxShadow: [
                if (_activeHemisphere != 'idle')
                  BoxShadow(
                    color: _activeHemisphere == 'analytical'
                        ? const Color(0xFF8B5CF6).withValues(alpha: 0.5)
                        : const Color(0xFF00E5FF).withValues(alpha: 0.5),
                    blurRadius: 8,
                  ),
              ],
            ),
          ),
          const Gap(10),
          Expanded(
            child: TextField(
              controller: _promptController,
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Ask JARVIS anything...',
                hintStyle: GoogleFonts.dmSans(
                  color: Colors.white30,
                  fontSize: 13,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onSubmitted: _sendPrompt,
              textInputAction: TextInputAction.send,
            ),
          ),
          IconButton(
            icon: _isThinking
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.8),
                    ),
                  )
                : const Icon(
                    Icons.arrow_upward_rounded,
                    color: Color(0xFF00E5FF),
                    size: 22,
                  ),
            onPressed: _isThinking
                ? null
                : () => _sendPrompt(_promptController.text),
          ),
        ],
      ),
    );
  }
}
