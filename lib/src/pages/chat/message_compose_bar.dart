import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/pigeon_colors.dart';

/// PIGEON™ — Message Compose Bar (Theme-Aware)
/// Glass input field with send button, per SKILL.md GlassInputField spec.
class MessageComposeBar extends StatefulWidget {
  final Function(String) onSend;
  final Function(String)? onChanged;
  const MessageComposeBar({super.key, required this.onSend, this.onChanged});

  @override
  State<MessageComposeBar> createState() => _MessageComposeBarState();
}

class _MessageComposeBarState extends State<MessageComposeBar> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final has = _controller.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    widget.onSend(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.only(
            left: 12,
            right: 8,
            top: 8,
            bottom: 8 + MediaQuery.of(context).padding.bottom,
          ),
          decoration: BoxDecoration(
            color: dark
                ? PigeonColors.darkBgBase.withValues(alpha: 0.82)
                : PigeonColors.lightBgBase.withValues(alpha: 0.75),
            border: Border(
              top: BorderSide(
                color: PigeonColors.glassBorder(context),
              ),
            ),
          ),
          child: Row(
            children: [
              // Attach button
              IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.add_rounded,
                  color: PigeonColors.textSecondary(context),
                  size: 24,
                ),
              ),

              // Input field
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: PigeonColors.glassFill(context),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: _hasText
                          ? PigeonColors.primaryBlue(context)
                              .withValues(alpha: 0.60)
                          : PigeonColors.glassBorder(context),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          style: TextStyle(
                            fontSize: 15,
                            color: PigeonColors.textPrimary(context),
                          ),
                          maxLines: 4,
                          minLines: 1,
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            hintStyle: TextStyle(
                              color: PigeonColors.textTertiary(context),
                              fontSize: 15,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                          ),
                          onSubmitted: (_) => _send(),
                          onChanged: widget.onChanged,
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: Icon(
                          Icons.emoji_emotions_outlined,
                          color: PigeonColors.textTertiary(context),
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 4),

              // Send / Mic button
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _hasText
                    ? _buildSendButton(context)
                    : IconButton(
                        key: const ValueKey('mic'),
                        onPressed: () {},
                        icon: Icon(
                          Icons.mic_rounded,
                          color: PigeonColors.textSecondary(context),
                          size: 24,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSendButton(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('send'),
      onTap: _send,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: PigeonColors.primaryGradient(context),
          boxShadow: [
            BoxShadow(
              color: PigeonColors.primaryBlue(context)
                  .withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.send_rounded,
          size: 18,
          color: Colors.white,
        ),
      ),
    );
  }
}
