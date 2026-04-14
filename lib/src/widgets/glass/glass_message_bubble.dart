import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/chat_model.dart';
import '../../theme/pigeon_colors.dart';

/// PIGEON™ — Glass Message Bubbles (Theme-Aware)
///
/// Three variants:
/// - Outgoing: blue→pink tinted glass (sent by current user)
/// - Incoming: frosted white/dark glass (received from others)
/// - AI/JARVIS: cyan-to-violet gradient glass
class GlassMessageBubble extends StatelessWidget {
  final String message;
  final String time;
  final bool isOutgoing;
  final bool isAI;
  final String? senderId;
  final String? senderAvatarValue;
  final String? senderName;
  final String? replyToName;
  final String? replyToContent;
  final Map<String, int>? reactions;
  final DeliveryStatus? deliveryStatus;
  final bool showTail;
  final VoidCallback? onLongPress;
  final void Function(String emoji)? onReactionTap;
  final VoidCallback? onAvatarTap;

  const GlassMessageBubble({
    super.key,
    required this.message,
    required this.time,
    this.isOutgoing = false,
    this.isAI = false,
    this.senderId,
    this.senderAvatarValue,
    this.senderName,
    this.replyToName,
    this.replyToContent,
    this.reactions,
    this.deliveryStatus,
    this.showTail = true,
    this.onLongPress,
    this.onReactionTap,
    this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          margin: EdgeInsets.only(
            left: isOutgoing ? 48 : 0,
            right: isOutgoing ? 12 : 48,
            bottom: 4,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: isOutgoing ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              // Avatar for incoming messages if provided
              if (!isOutgoing && senderName != null && senderId != null) ...[
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: onAvatarTap,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 2),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: PigeonColors.primaryGradient(context),
                    ),
                    child: Center(
                      child: Text(
                        senderAvatarValue?.isNotEmpty == true ? senderAvatarValue! : '👤',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ] else if (!isOutgoing) ...[
                const SizedBox(width: 16),
              ],
              
              Flexible(
                child: ClipRRect(
                  borderRadius: _borderRadius,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      decoration: _getDecoration(context),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Sender name (for groups)
                    if (senderName != null && !isOutgoing) ...[
                      Text(
                        senderName!,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isAI
                              ? PigeonColors.accentPink(context)
                              : PigeonColors.primaryBlue(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],

                    // Reply quote
                    if (replyToContent != null) ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: PigeonColors.isDark(context)
                              ? Colors.white.withValues(alpha: 0.06)
                              : PigeonColors.lightPrimaryBlue
                                  .withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border(
                            left: BorderSide(
                              color: PigeonColors.primaryBlue(context)
                                  .withValues(alpha: 0.6),
                              width: 3,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              replyToName ?? 'User',
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: PigeonColors.primaryBlue(context),
                              ),
                            ),
                            Text(
                              replyToContent!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                color: PigeonColors.textSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // AI label
                    if (isAI) ...[
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome_rounded,
                              size: 12,
                              color: PigeonColors.accentPink(context)),
                          const SizedBox(width: 4),
                          Text(
                            'JARVIS',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: PigeonColors.accentPink(context),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],

                    // Message content
                    Text(
                      message,
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        color: PigeonColors.textPrimary(context),
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Time & delivery status row
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          time,
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            color: PigeonColors.textTertiary(context),
                          ),
                        ),
                        if (isOutgoing && deliveryStatus != null) ...[
                          const SizedBox(width: 4),
                          _buildDeliveryIcon(context),
                        ],
                      ],
                    ),

                    // Reactions
                    if (reactions != null && reactions!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 4,
                        children: reactions!.entries
                            .map((e) => GestureDetector(
                                  onTap: onReactionTap != null
                                      ? () => onReactionTap!(e.key)
                                      : null,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: PigeonColors.glassFill(context),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color:
                                              PigeonColors.glassBorder(context)),
                                    ),
                                    child: Text(
                                      '${e.key} ${e.value}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds proper tick icons for delivery status
  Widget _buildDeliveryIcon(BuildContext context) {
    switch (deliveryStatus!) {
      case DeliveryStatus.sending:
        return Icon(
          Icons.access_time_rounded,
          size: 14,
          color: PigeonColors.textTertiary(context),
        );
      case DeliveryStatus.sent:
        return Icon(
          Icons.check_rounded,
          size: 14,
          color: PigeonColors.textTertiary(context),
        );
      case DeliveryStatus.delivered:
        return Icon(
          Icons.done_all_rounded,
          size: 14,
          color: PigeonColors.textTertiary(context),
        );
      case DeliveryStatus.read:
        return Icon(
          Icons.done_all_rounded,
          size: 14,
          color: PigeonColors.primaryBlue(context),
        );
    }
  }

  BorderRadius get _borderRadius {
    if (isOutgoing) {
      return BorderRadius.only(
        topLeft: const Radius.circular(20),
        topRight: const Radius.circular(20),
        bottomLeft: const Radius.circular(20),
        bottomRight: Radius.circular(showTail ? 4 : 20),
      );
    }
    return BorderRadius.only(
      topLeft: const Radius.circular(20),
      topRight: const Radius.circular(20),
      bottomLeft: Radius.circular(showTail ? 4 : 20),
      bottomRight: const Radius.circular(20),
    );
  }

  BoxDecoration _getDecoration(BuildContext context) {
    final dark = PigeonColors.isDark(context);

    if (isAI) {
      return BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  PigeonColors.darkAiCyan.withValues(alpha: 0.12),
                  PigeonColors.darkViolet.withValues(alpha: 0.12),
                ]
              : [
                  PigeonColors.lightAiCyan.withValues(alpha: 0.20),
                  PigeonColors.lightViolet.withValues(alpha: 0.15),
                ],
        ),
        borderRadius: _borderRadius,
        border: Border.all(
          color: dark
              ? PigeonColors.darkAiCyan.withValues(alpha: 0.30)
              : PigeonColors.lightAiCyan.withValues(alpha: 0.50),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (dark ? PigeonColors.darkAiCyan : PigeonColors.lightAiCyan)
                .withValues(alpha: dark ? 0.10 : 0.20),
            blurRadius: 30,
          ),
        ],
      );
    }

    if (isOutgoing) {
      return BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  PigeonColors.darkPrimaryBlue.withValues(alpha: 0.22),
                  PigeonColors.darkAccentPink.withValues(alpha: 0.14),
                ]
              : [
                  PigeonColors.lightPrimaryBlue.withValues(alpha: 0.25),
                  PigeonColors.lightAccentPink.withValues(alpha: 0.15),
                ],
        ),
        borderRadius: _borderRadius,
        border: Border.all(
          color: dark
              ? PigeonColors.darkPrimaryBlue.withValues(alpha: 0.35)
              : PigeonColors.lightPrimaryBlue.withValues(alpha: 0.40),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: PigeonColors.primaryBlue(context)
                .withValues(alpha: dark ? 0.18 : 0.20),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      );
    }

    return BoxDecoration(
      color: dark
          ? Colors.white.withValues(alpha: 0.06)
          : Colors.white.withValues(alpha: 0.55),
      borderRadius: _borderRadius,
      border: Border.all(
        color: dark
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.80),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: dark
              ? Colors.black.withValues(alpha: 0.25)
              : PigeonColors.lightPrimaryBlue.withValues(alpha: 0.08),
          blurRadius: 20,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}
