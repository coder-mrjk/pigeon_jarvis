import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';

/// PIGEON Glass Navigation Bar — Theme-aware bottom nav with glass styling
///
/// Light: frosted sky-blue glass. Dark: frosted navy glass.
/// Active indicator pill with Blue→Pink gradient tint.
/// JARVIS tab (center) uses pink accent when active per SKILL.md.
class GlassNavigationBar extends StatelessWidget {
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
    _NavItem(icon: null, label: 'JARVIS', isJarvis: true), // Custom icon
    _NavItem(icon: Icons.search_rounded, label: 'Search'),
    _NavItem(icon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 36, sigmaY: 36),
        child: Container(
          height: PigeonSpacing.bottomNavHeight +
              MediaQuery.of(context).padding.bottom,
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
          decoration: BoxDecoration(
            color: PigeonColors.navBarBg(context),
            border: Border(
              top: BorderSide(
                color: PigeonColors.navBarBorder(context),
                width: 1,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (index) {
              final isActive = currentIndex == index;
              return _NavItemWidget(
                item: _items[index],
                isActive: isActive,
                onTap: () => onTap(index),
                isDark: dark,
              );
            }),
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
            // Active pill indicator
            AnimatedContainer(
              duration: PigeonSpacing.durationNormal,
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                gradient: isActive
                    ? LinearGradient(
                        colors: [
                          PigeonColors.primaryBlue(context)
                              .withValues(alpha: item.isJarvis ? 0.08 : 0.15),
                          PigeonColors.accentPink(context)
                              .withValues(alpha: item.isJarvis ? 0.15 : 0.08),
                        ],
                      )
                    : null,
                color: isActive ? null : Colors.transparent,
                borderRadius:
                    BorderRadius.circular(PigeonSpacing.radiusFull),
                border: isActive
                    ? Border.all(
                        color: activeColor.withValues(alpha: 0.35),
                        width: 1,
                      )
                    : null,
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: activeColor.withValues(alpha: 0.25),
                          blurRadius: 14,
                        ),
                      ]
                    : null,
              ),
              child: AnimatedScale(
                scale: isActive ? 1.12 : 1.0,
                duration: PigeonSpacing.durationNormal,
                curve: Curves.easeOutCubic,
                child: item.isJarvis
                    ? Image.asset(
                        'assets/images/jarvis_icon.png',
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
                                  color: activeColor.withValues(alpha: 0.60),
                                  blurRadius: 12,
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
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? activeColor : inactiveColor,
              ),
              child: Text(item.label),
            ),
          ],
        ),
      ),
    );
  }
}
