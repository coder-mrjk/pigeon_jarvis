import 'package:flutter/material.dart';
import '../theme/pigeon_colors.dart';
import '../theme/pigeon_spacing.dart';

/// PIGEON Avatar Widget — Premium glassmorphism avatar with
/// Instagram-style gradient ring, color glow, and pulse animation.
class AvatarWidget extends StatelessWidget {
  final String? displayName;
  final String? userId;
  final double size;
  final bool showOnlineIndicator;
  final bool isOnline;
  final String? avatarValue;
  final bool showGradientRing;

  const AvatarWidget({
    super.key,
    this.displayName,
    this.userId,
    this.size = PigeonSpacing.avatarList,
    this.showOnlineIndicator = false,
    this.isOnline = false,
    this.avatarValue,
    this.showGradientRing = false,
  });

  Color _getAvatarColor() {
    if (userId == null || userId!.isEmpty) return PigeonColors.lightPrimaryBlue;
    final hash = userId.hashCode.abs();
    return PigeonColors.avatarGradients[
        hash % PigeonColors.avatarGradients.length];
  }

  String _getInitials() {
    if (displayName == null || displayName!.isEmpty) return '?';
    final parts = displayName!.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final color = _getAvatarColor();
    final initials = _getInitials();
    final ringWidth = size > 60 ? 3.0 : 2.0;

    return SizedBox(
      width: size + (showGradientRing ? ringWidth * 2 + 4 : 0),
      height: size + (showGradientRing ? ringWidth * 2 + 4 : 0),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Ambient color glow behind avatar
          if (size >= 56)
            Container(
              width: size * 0.7,
              height: size * 0.7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.25),
                    blurRadius: size * 0.5,
                    spreadRadius: size * 0.05,
                  ),
                ],
              ),
            ),

          // Instagram-style gradient ring
          if (showGradientRing)
            Container(
              width: size + ringWidth * 2 + 4,
              height: size + ringWidth * 2 + 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: PigeonColors.storyRingColors,
                ),
              ),
              child: Center(
                child: Container(
                  width: size + 4,
                  height: size + 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: PigeonColors.bgBase(context),
                  ),
                ),
              ),
            ),

          // Main avatar circle
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color,
                  color.withValues(alpha: 0.7),
                ],
              ),
              border: Border.all(
                color: showGradientRing
                    ? Colors.transparent
                    : PigeonColors.glassBorder(context),
                width: showGradientRing ? 0 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.20),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: (avatarValue != null && avatarValue!.isNotEmpty && _isEmoji(avatarValue!))
                  ? Text(
                      avatarValue!,
                      style: TextStyle(fontSize: size * 0.5),
                    )
                  : Text(
                      initials,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size * 0.36,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
            ),
          ),

          // Online indicator dot with pulse effect
          if (showOnlineIndicator && isOnline)
            Positioned(
              bottom: showGradientRing ? 2 : 0,
              right: showGradientRing ? 2 : 0,
              child: Container(
                width: size * 0.28,
                height: size * 0.28,
                decoration: BoxDecoration(
                  color: PigeonColors.green(context),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: PigeonColors.bgBase(context),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: PigeonColors.green(context).withValues(alpha: 0.5),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  bool _isEmoji(String str) {
    if (str.isEmpty) return false;
    // Check if the string contains any emoji character (simplified check)
    return RegExp(r'(\u00a9|\u00ae|[\u2000-\u3300]|\ud83c[\ud000-\udfff]|\ud83d[\ud000-\udfff]|\ud83e[\ud000-\udfff])').hasMatch(str);
  }
}
