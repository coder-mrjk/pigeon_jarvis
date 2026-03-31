import 'package:flutter/material.dart';
import '../theme/pigeon_colors.dart';
import '../theme/pigeon_spacing.dart';

/// PIGEON Avatar Widget — User avatar component (Theme-Aware)
class AvatarWidget extends StatelessWidget {
  final String? displayName;
  final String? userId;
  final double size;
  final bool showOnlineIndicator;
  final bool isOnline;
  final String? avatarValue;

  const AvatarWidget({
    super.key,
    this.displayName,
    this.userId,
    this.size = PigeonSpacing.avatarList,
    this.showOnlineIndicator = false,
    this.isOnline = false,
    this.avatarValue,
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

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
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
                color: PigeonColors.glassBorder(context),
                width: 1.5,
              ),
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
          // Online indicator dot
          if (showOnlineIndicator && isOnline)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: size * 0.28,
                height: size * 0.28,
                decoration: BoxDecoration(
                  color: PigeonColors.green(context),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: PigeonColors.bgBase(context),
                    width: 2,
                  ),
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
