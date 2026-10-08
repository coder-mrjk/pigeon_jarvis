import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/pigeon_colors.dart';
import '../../widgets/pigeon_emoji_picker.dart';
import '../../models/chat_model.dart';
import '../../widgets/chat/ghostwriter_pill_widget.dart';

/// PIGEON™ — Message Compose Bar (Theme-Aware)
/// Supports: emoji picker, @mention overlay, file attachment placeholder.
class MessageComposeBar extends StatefulWidget {
  final Function(String) onSend;
  final Function(String)? onChanged;
  final List<Map<String, dynamic>> groupMembers; // Optional — for @mention
  final bool isReadOnly; // For announcement channels
  final Message? replyingTo;
  final String? replyingToName;
  final VoidCallback? onCancelReply;

  const MessageComposeBar({
    super.key,
    required this.onSend,
    this.onChanged,
    this.groupMembers = const [],
    this.isReadOnly = false,
    this.replyingTo,
    this.replyingToName,
    this.onCancelReply,
  });

  @override
  State<MessageComposeBar> createState() => _MessageComposeBarState();
}

class _MessageComposeBarState extends State<MessageComposeBar> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _hasText = false;
  bool _showEmojiPicker = false;
  List<Map<String, dynamic>> _mentionSuggestions = [];
  int _mentionStart = -1;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
    _focusNode.addListener(() {
      if (_focusNode.hasFocus && _showEmojiPicker) {
        setState(() => _showEmojiPicker = false);
      }
    });
  }

  void _onTextChanged() {
    final text = _controller.text;
    final has = text.isNotEmpty;
    if (has != _hasText) setState(() => _hasText = has);
    widget.onChanged?.call(text);

    // @mention detection
    final cursor = _controller.selection.baseOffset;
    if (cursor < 0) return;
    final textBefore = text.substring(0, cursor);
    final atIndex = textBefore.lastIndexOf('@');
    if (atIndex >= 0 && (atIndex == 0 || text[atIndex - 1] == ' ')) {
      final query = textBefore.substring(atIndex + 1);
      if (!query.contains(' ') && widget.groupMembers.isNotEmpty) {
        final filtered = widget.groupMembers.where((m) {
          final username = (m['username'] as String? ?? '').toLowerCase();
          final name = (m['displayName'] as String? ?? '').toLowerCase();
          return username.startsWith(query.toLowerCase()) || name.startsWith(query.toLowerCase());
        }).toList();
        setState(() { _mentionSuggestions = filtered; _mentionStart = atIndex; });
        return;
      }
    }
    if (_mentionSuggestions.isNotEmpty) setState(() { _mentionSuggestions = []; _mentionStart = -1; });
  }

  void _insertMention(String username) {
    final cursor = _controller.selection.baseOffset;
    final text = _controller.text;
    final before = text.substring(0, _mentionStart);
    final after = text.substring(cursor);
    final newText = '$before@$username $after';
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: before.length + username.length + 2),
    );
    setState(() { _mentionSuggestions = []; _mentionStart = -1; });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    if (_controller.text.trim().isNotEmpty) {
      widget.onSend(_controller.text);
      _controller.clear();
      setState(() => _mentionSuggestions = []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);

    // Read-only announcement banner
    if (widget.isReadOnly) {
      return ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: EdgeInsets.only(
              left: 20, right: 20, top: 14,
              bottom: 14 + MediaQuery.of(context).padding.bottom,
            ),
            decoration: BoxDecoration(
              color: dark ? PigeonColors.darkBgBase.withValues(alpha: 0.80) : PigeonColors.lightBgBase.withValues(alpha: 0.72),
              border: Border(top: BorderSide(color: PigeonColors.glassBorder(context))),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.campaign_rounded, color: PigeonColors.amber(context), size: 20),
              const SizedBox(width: 8),
              Text('📢 Announcements only — only admins can send here.',
                style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textSecondary(context))),
            ]),
          ),
        ),
      );
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: dark
                ? PigeonColors.darkBgBase.withValues(alpha: 0.82)
                : PigeonColors.lightBgBase.withValues(alpha: 0.75),
            border: Border(top: BorderSide(color: PigeonColors.glassBorder(context))),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // @mention suggestions overlay
              if (_mentionSuggestions.isNotEmpty)
                Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  decoration: BoxDecoration(
                    color: PigeonColors.bgSurface(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: PigeonColors.glassBorder(context)),
                    boxShadow: [BoxShadow(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.1), blurRadius: 12)],
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemCount: _mentionSuggestions.length,
                    itemBuilder: (context, index) {
                      final member = _mentionSuggestions[index];
                      final username = member['username'] as String? ?? '';
                      final name = member['displayName'] as String? ?? '';
                      final avatar = member['avatarValue'] as String? ?? '👤';
                      return ListTile(
                        dense: true,
                        leading: Text(avatar, style: const TextStyle(fontSize: 20)),
                        title: Text(name, style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
                        subtitle: Text('@$username', style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
                        onTap: () => _insertMention(username),
                      );
                    },
                  ),
                ),

              // Reply preview
              if (widget.replyingTo != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: dark ? Colors.white.withValues(alpha: 0.05) : PigeonColors.lightPrimaryBlue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border(left: BorderSide(color: PigeonColors.primaryBlue(context), width: 3)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.replyingToName ?? 'User',
                              style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: PigeonColors.primaryBlue(context)),
                            ),
                            Text(
                              widget.replyingTo!.content,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textSecondary(context)),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: widget.onCancelReply,
                        icon: Icon(Icons.close_rounded, size: 18, color: PigeonColors.textTertiary(context)),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),

              // Ghostwriter Cyber-Pill™ floating indicator when user has typed text
              if (_hasText)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: GhostwriterPillWidget(
                      textController: _controller,
                      onTransformed: () {
                        setState(() {});
                      },
                    ),
                  ),
                ),

              Padding(
                padding: EdgeInsets.only(
                  left: 12, right: 8, top: 8,
                  bottom: _showEmojiPicker ? 8 : (8 + MediaQuery.of(context).padding.bottom),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: PigeonColors.glassFill(context),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: _hasText
                                ? PigeonColors.primaryBlue(context).withValues(alpha: 0.60)
                                : PigeonColors.glassBorder(context),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: KeyboardListener(
                                focusNode: FocusNode(skipTraversal: true),
                                onKeyEvent: (event) {
                                  if (event is! KeyDownEvent) return;
                                  final isDesktopOrWeb = kIsWeb ||
                                    defaultTargetPlatform == TargetPlatform.windows ||
                                    defaultTargetPlatform == TargetPlatform.macOS ||
                                    defaultTargetPlatform == TargetPlatform.linux;
                                  if (!isDesktopOrWeb) return;

                                  // Esc → close emoji picker or unfocus
                                  if (event.logicalKey == LogicalKeyboardKey.escape) {
                                    if (_showEmojiPicker) {
                                      setState(() => _showEmojiPicker = false);
                                      _focusNode.requestFocus();
                                    } else {
                                      _focusNode.unfocus();
                                    }
                                    return;
                                  }

                                  // Enter without Shift → send message
                                  if (event.logicalKey == LogicalKeyboardKey.enter &&
                                    !HardwareKeyboard.instance.isShiftPressed) {
                                    // Prevent the newline from being inserted
                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                      final text = _controller.text;
                                      if (text.endsWith('\n')) {
                                        _controller.text = text.substring(0, text.length - 1);
                                      }
                                      _send();
                                    });
                                  }
                                  // Shift+Enter → newline (default behavior, no action needed)
                                },
                                child: TextField(
                                  controller: _controller,
                                  focusNode: _focusNode,
                                  style: TextStyle(fontSize: 15, color: PigeonColors.textPrimary(context)),
                                  maxLines: 4,
                                  minLines: 1,
                                  textCapitalization: TextCapitalization.sentences,
                                  textInputAction: TextInputAction.newline,
                                  decoration: InputDecoration(
                                    hintText: widget.groupMembers.isNotEmpty ? 'Message... (@ to mention)' : 'Type a message...',
                                    hintStyle: TextStyle(color: PigeonColors.textTertiary(context), fontSize: 15),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _showEmojiPicker = !_showEmojiPicker;
                                  if (_showEmojiPicker) {
                                    _focusNode.unfocus();
                                  } else {
                                    _focusNode.requestFocus();
                                  }
                                });
                              },
                              icon: Icon(
                                _showEmojiPicker ? Icons.keyboard_rounded : Icons.emoji_emotions_outlined,
                                color: PigeonColors.textTertiary(context), size: 22,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _hasText
                          ? _buildSendButton(context)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
              if (_showEmojiPicker)
                Padding(
                  padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
                  child: PigeonEmojiPicker(textEditingController: _controller),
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
        width: 40, height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: PigeonColors.primaryGradient(context),
          boxShadow: [BoxShadow(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: const Icon(Icons.send_rounded, size: 18, color: Colors.white),
      ),
    );
  }
}
