import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/pigeon_colors.dart';
import '../ai/jarvis_logo_widget.dart';

/// 🍎 PIGEON™ Glass Navigation Bar — Apple Music-Style Split Floating Glass Architecture
/// Features:
/// 1. Primary Frosted Glass Capsule (Left): 4 tabs [Chats, Groups, JARVIS, Profile]
///    with smooth animated frosted squircle pill highlight for the active tab.
/// 2. Standalone Floating Circular Glass Island (Right): [Search] button.
/// 3. Liquid crystal glassmorphism: 35px blur, subtle specular border, ambient drop shadow.
class GlassNavigationBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const GlassNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  /// Main capsule tabs (indices 0, 1, 2, 3)
  static const mainTabs = [
    _NavItem(icon: Icons.chat_bubble_rounded, label: 'Chats'),
    _NavItem(icon: Icons.group_rounded, label: 'Groups'),
    _NavItem(icon: null, label: 'JARVIS', isJarvis: true),
    _NavItem(icon: Icons.person_rounded, label: 'Profile'),
  ];

  /// Search tab is index 4 (the standalone circle island)
  static const searchIndex = 4;

  @override
  State<GlassNavigationBar> createState() => _GlassNavigationBarState();
}

class _GlassNavigationBarState extends State<GlassNavigationBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;
  int _lastTappedIndex = -1;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.88), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.88, end: 1.08), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() => _lastTappedIndex = index);
    _bounceController.forward(from: 0);
    widget.onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final isSearchActive = widget.currentIndex == GlassNavigationBar.searchIndex;

    return SafeArea(
      bottom: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ─── 1. Primary Frosted Capsule (4 Tabs) ───
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
                  child: Container(
                    height: 64,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color(0xFF131D33).withValues(alpha: 0.70)
                          : Colors.white.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(36),
                      border: Border.all(
                        color: dark
                            ? Colors.white.withValues(alpha: 0.14)
                            : Colors.white.withValues(alpha: 0.60),
                        width: 0.9,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: dark
                              ? Colors.black.withValues(alpha: 0.45)
                              : PigeonColors.lightPrimaryBlue.withValues(alpha: 0.12),
                          blurRadius: 24,
                          spreadRadius: 1,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(GlassNavigationBar.mainTabs.length, (index) {
                        final isActive = widget.currentIndex == index;
                        return Expanded(
                          child: AnimatedBuilder(
                            animation: _bounceAnimation,
                            builder: (context, child) {
                              final scale = (_lastTappedIndex == index)
                                  ? _bounceAnimation.value
                                  : 1.0;
                              return Transform.scale(scale: scale, child: child);
                            },
                            child: _AppleMusicNavItemWidget(
                              item: GlassNavigationBar.mainTabs[index],
                              isActive: isActive,
                              onTap: () => _onItemTapped(index),
                              isDark: dark,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 10),

            // ─── 2. Standalone Floating Circular Island (Search) ───
            AnimatedBuilder(
              animation: _bounceAnimation,
              builder: (context, child) {
                final scale = (_lastTappedIndex == GlassNavigationBar.searchIndex)
                    ? _bounceAnimation.value
                    : 1.0;
                return Transform.scale(scale: scale, child: child);
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
                  child: GestureDetector(
                    onTap: () => _onItemTapped(GlassNavigationBar.searchIndex),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: isSearchActive
                            ? (dark
                                ? PigeonColors.primaryBlue(context).withValues(alpha: 0.28)
                                : PigeonColors.primaryBlue(context).withValues(alpha: 0.16))
                            : (dark
                                ? const Color(0xFF131D33).withValues(alpha: 0.70)
                                : Colors.white.withValues(alpha: 0.75)),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSearchActive
                              ? PigeonColors.primaryBlue(context).withValues(alpha: 0.6)
                              : (dark
                                  ? Colors.white.withValues(alpha: 0.14)
                                  : Colors.white.withValues(alpha: 0.60)),
                          width: 0.9,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isSearchActive
                                ? PigeonColors.primaryBlue(context).withValues(alpha: 0.35)
                                : (dark
                                    ? Colors.black.withValues(alpha: 0.40)
                                    : PigeonColors.lightPrimaryBlue.withValues(alpha: 0.10)),
                            blurRadius: isSearchActive ? 20 : 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.search_rounded,
                          size: 24,
                          color: isSearchActive
                              ? PigeonColors.primaryBlue(context)
                              : PigeonColors.textSecondary(context),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData? icon;
  final String label;
  final bool isJarvis;

  const _NavItem({this.icon, required this.label, this.isJarvis = false});
}

class _AppleMusicNavItemWidget extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final VoidCallback onTap;
  final bool isDark;

  const _AppleMusicNavItemWidget({
    required this.item,
    required this.isActive,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    // JARVIS tab uses neon cyan or accent pink; others use primary blue or rose
    final activeColor = item.isJarvis
        ? const Color(0xFF00E5FF)
        : (isDark ? const Color(0xFFFA2D48) : const Color(0xFFE91E8C));
    final inactiveColor = PigeonColors.textTertiary(context);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: isActive
              ? (isDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.06))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: isActive
              ? Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.15)
                      : Colors.white.withValues(alpha: 0.8),
                  width: 0.8,
                )
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (item.isJarvis)
              JarvisLogoWidget(
                size: 20,
                isAnimated: isActive,
                isGlowing: isActive,
                glowColor: const Color(0xFF00E5FF),
              )
            else
              Icon(
                item.icon,
                size: 20,
                color: isActive ? activeColor : inactiveColor,
                shadows: isActive
                    ? [
                        Shadow(
                          color: activeColor.withValues(alpha: 0.45),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmSans(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? activeColor : inactiveColor,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
