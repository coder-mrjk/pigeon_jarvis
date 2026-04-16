import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../models/ai_models.dart';
import '../../services/mock_data.dart';
import '../../theme/pigeon_colors.dart';
import '../../widgets/glass/glass_card.dart';

/// PIGEON™ — JARVIS AI Home Screen (Theme-Aware)
class AIHomeScreen extends StatelessWidget {
  const AIHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
        decoration: BoxDecoration(
          color: PigeonColors.bgBase(context),
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.2,
            colors: [
              PigeonColors.aiCyan(context).withValues(alpha: dark ? 0.05 : 0.10),
              PigeonColors.violet(context).withValues(alpha: dark ? 0.03 : 0.06),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: Stack(
          children: [
            // JARVIS Background Logo Subtle Watermark
            Positioned.fill(
              child: Center(
                child: Opacity(
                  opacity: 0.08,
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
                // ─── App Bar ──────────────────────
                SliverAppBar(
              floating: true,
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              toolbarHeight: 60,
              title: Row(
                children: [
                  // JARVIS avatar icon
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: PigeonColors.accentPink(context).withValues(alpha: 0.30),
                          blurRadius: 12,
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
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [
                        PigeonColors.aiCyan(context),
                        PigeonColors.violet(context),
                      ],
                    ).createShader(bounds),
                    child: Text(
                      'JARVIS',
                      style: GoogleFonts.outfit(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.history_rounded, color: PigeonColors.textSecondary(context)),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.settings_rounded, color: PigeonColors.textSecondary(context)),
                ),
              ],
            ),

            // ─── Development Marquee ──────────
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: PigeonColors.accentPink(context).withValues(alpha: 0.15),
                  border: Border.symmetric(
                    horizontal: BorderSide(color: PigeonColors.accentPink(context).withValues(alpha: 0.3)),
                  ),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '🚧 PIGEON\'s AI JARVIS is currently under heavy development. Stay tuned for version 2.0! 🚧     ' * 5,
                        style: GoogleFonts.dmMono(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: PigeonColors.accentPink(context),
                          letterSpacing: 1.2,
                        ),
                      ).animate(onPlay: (controller) => controller.repeat())
                       .slideX(begin: 0, end: -0.2, duration: 8000.ms, curve: Curves.linear), 
                    ],
                  ),
                ),
              ),
            ),

            // ─── Model Selector ───────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    _buildModelChip(context, 'Gemini', Icons.auto_awesome, PigeonColors.primaryBlue(context), true),
                    const Gap(8),
                    _buildModelChip(context, 'GPT-4o', Icons.psychology_rounded, PigeonColors.green(context), false),
                    const Gap(8),
                    _buildModelChip(context, 'Auto', Icons.bolt_rounded, PigeonColors.amber(context), false),
                  ],
                ),
              ),
            ),

            // ─── Suggested Prompts ────────────
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: MockData.suggestedPrompts.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(
                          MockData.suggestedPrompts[index],
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: PigeonColors.accentPink(context),
                          ),
                        ),
                        onPressed: () {},
                        backgroundColor: PigeonColors.accentPink(context).withValues(alpha: 0.08),
                        side: BorderSide(
                          color: PigeonColors.accentPink(context).withValues(alpha: 0.2),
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

            // ─── Section Header ───────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Text(
                  'CONVERSATIONS',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: PigeonColors.textTertiary(context),
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),

            // ─── Thread List ──────────────────
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final thread = MockData.aiThreads[index];
                    return _buildThreadItem(context, thread, index);
                  },
                  childCount: MockData.aiThreads.length,
                ),
              ),
            ),

            const SliverToBoxAdapter(child: Gap(100)),
          ],
        ),
        ],
        ),
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  Widget _buildModelChip(BuildContext context, String label, IconData icon, Color color, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: selected
            ? color.withValues(alpha: 0.15)
            : PigeonColors.glassFill(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected
              ? color.withValues(alpha: 0.40)
              : PigeonColors.glassBorder(context),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: selected ? color : PigeonColors.textTertiary(context)),
          const Gap(6),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? color : PigeonColors.textTertiary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThreadItem(BuildContext context, AIThread thread, int index) {
    final providerColor = thread.provider == AIProvider.gemini
        ? PigeonColors.primaryBlue(context)
        : thread.provider == AIProvider.gpt
            ? PigeonColors.green(context)
            : PigeonColors.amber(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: GlassCard(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  PigeonColors.accentPink(context).withValues(alpha: 0.15),
                  PigeonColors.violet(context).withValues(alpha: 0.15),
                ],
              ),
              border: Border.all(
                color: PigeonColors.accentPink(context).withValues(alpha: 0.25),
              ),
            ),
            child: Icon(
              thread.isPinned ? Icons.push_pin_rounded : Icons.chat_bubble_outline_rounded,
              size: 20,
              color: PigeonColors.accentPink(context),
            ),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  thread.threadName,
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: PigeonColors.textPrimary(context),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: providerColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  thread.provider.name.toUpperCase(),
                  style: GoogleFonts.dmSans(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: providerColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    thread.lastMessagePreview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: PigeonColors.textSecondary(context),
                    ),
                  ),
                ),
                const Gap(8),
                Text(
                  MockData.formatTimeAgo(thread.lastUsed),
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: PigeonColors.textTertiary(context),
                  ),
                ),
              ],
            ),
          ),
          onTap: () {},
        ),
      ),
    ).animate()
        .fadeIn(duration: 300.ms, delay: Duration(milliseconds: index * 80))
        .slideX(begin: -0.03, end: 0, duration: 300.ms, curve: Curves.easeOutCubic);
  }

  Widget _buildFAB(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [PigeonColors.accentPink(context), PigeonColors.violet(context)],
        ),
        boxShadow: [
          BoxShadow(
            color: PigeonColors.accentPink(context).withValues(alpha: 0.40),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
    );
  }
}
