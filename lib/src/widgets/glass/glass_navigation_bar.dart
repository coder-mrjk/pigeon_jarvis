import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';

/// PIGEON Glass Navigation Bar — Premium bottom nav with glass styling,
/// bouncy tab animation, floating gradient pill indicator, and
/// deep glass blur. Theme-aware per SKILL.md.
class GlassNavigationBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const GlassNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    _NavItem(icon: Icons.chat_bubble_rounded, label: 'Chats'),
    _NavItem(icon: Icons.group_rounded, label: 'Groups'),
    _NavItem(icon: null, label: 'JARVIS', isJarvis: true),
    _NavItem(icon: Icons.search_rounded, label: 'Search'),
    _NavItem(icon: Icons.person_rounded, label: 'Profile'),
  ];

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
      duration: const Duration(milliseconds: 400),
    );
    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.85), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.15), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 40),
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

    return SafeArea(
      bottom: true,
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40), // Apple-style pill shape
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
            child: Container(
              height: 70, // Fixed height for the pill
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: dark 
                    ? const Color(0xFF1E293B).withValues(alpha: 0.55)
                    : Colors.white.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color: dark
                      ? Colors.white.withValues(alpha: 0.12)
                      : Colors.white.withValues(alpha: 0.5),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: dark
                        ? Colors.black.withValues(alpha: 0.4)
                        : PigeonColors.lightPrimaryBlue.withValues(alpha: 0.1),
                    blurRadius: 30,
                    spreadRadius: 2,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(GlassNavigationBar._items.length, (index) {
                  final isActive = widget.currentIndex == index;
                  return AnimatedBuilder(
                    animation: _bounceAnimation,
                    builder: (context, child) {
                      final scale = (_lastTappedIndex == index)
                          ? _bounceAnimation.value
                          : 1.0;
                      return Transform.scale(
                        scale: scale,
                        child: child,
                      );
                    },
                    child: _NavItemWidget(
                      item: GlassNavigationBar._items[index],
                      isActive: isActive,
                      onTap: () => _onItemTapped(index),
                      isDark: dark,
                    ),
                  );
                }),
              ),
            ),
          ),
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

class _NavItemWidget extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final VoidCallback onTap;
  final bool isDark;

  const _NavItemWidget({
    required this.item,
    required this.isActive,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    // JARVIS tab uses pink when active, others use blue
    final activeColor = item.isJarvis
        ? PigeonColors.accentPink(context)
        : PigeonColors.primaryBlue(context);
    final inactiveColor = PigeonColors.textTertiary(context);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Active pill indicator with gradient
            AnimatedContainer(
              duration: PigeonSpacing.durationNormal,
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                gradient: isActive
                    ? LinearGradient(
                        colors: [
                          PigeonColors.primaryBlue(context)
                              .withValues(alpha: item.isJarvis ? 0.08 : 0.18),
                          PigeonColors.accentPink(context)
                              .withValues(alpha: item.isJarvis ? 0.18 : 0.08),
                        ],
                      )
                    : null,
                color: isActive ? null : Colors.transparent,
                borderRadius:
                    BorderRadius.circular(PigeonSpacing.radiusFull),
                border: isActive
                    ? Border.all(
                        color: activeColor.withValues(alpha: 0.40),
                        width: 1,
                      )
                    : null,
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: activeColor.withValues(alpha: 0.30),
                          blurRadius: 16,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: AnimatedScale(
                scale: isActive ? 1.15 : 1.0,
                duration: PigeonSpacing.durationNormal,
                curve: Curves.easeOutCubic,
                child: item.isJarvis
                    ? Image.asset(
                        'assets/images/jarvis_icon_transparent.png',
                        width: 24,
                        height: 24,
                        color: isActive ? activeColor : inactiveColor,
                        colorBlendMode: BlendMode.srcIn,
                      )
                    : Icon(
                        item.icon,
                        size: 24,
                        color: isActive ? activeColor : inactiveColor,
                        shadows: isActive
                            ? [
                                Shadow(
                                  color: activeColor.withValues(alpha: 0.70),
                                  blurRadius: 16,
                                ),
                              ]
                            : null,
                      ),
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: PigeonSpacing.durationFast,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                color: isActive ? activeColor : inactiveColor,
                letterSpacing: isActive ? 0.3 : 0,
              ),
              child: Text(item.label),
            ),
          ],
        ),
      ),
    );
  }
}
