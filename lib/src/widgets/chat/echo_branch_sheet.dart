import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../models/chat_model.dart';
import '../../theme/pigeon_colors.dart';

/// 🔀 Echo Branches™
/// Expandable spatial micro-threads branching off any individual message.
/// Allows side discussions and deep debates without spamming the main group feed.
class EchoBranchSheet extends StatefulWidget {
  final Message rootMessage;
  final String senderName;

  const EchoBranchSheet({
    super.key,
    required this.rootMessage,
    required this.senderName,
  });

  static void show(BuildContext context, Message message, String senderName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => EchoBranchSheet(
        rootMessage: message,
        senderName: senderName,
      ),
    );
  }

  @override
  State<EchoBranchSheet> createState() => _EchoBranchSheetState();
}

class _EchoBranchSheetState extends State<EchoBranchSheet> {
  final TextEditingController _commentController = TextEditingController();
  final List<Map<String, dynamic>> _microThread = [];

  @override
  void initState() {
    super.initState();
    // Seed initial branch sample
    _microThread.add({
      'sender': 'Jarvis Observer',
      'text': 'Echo Branch initiated for message: "${widget.rootMessage.content}". Micro-thread is spatial and scoped.',
      'time': 'Just now',
      'isAI': true,
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _addBranchNote() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _microThread.add({
        'sender': 'You',
        'text': text,
        'time': 'Just now',
        'isAI': false,
      });
      _commentController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = PigeonColors.isDark(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0A0F24) : const Color(0xFFF0F4FF),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: const Color(0xFF8B5CF6).withValues(alpha: 0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.25),
                blurRadius: 24,
                spreadRadius: 2,
              )
            ],
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                      ),
                      child: const Icon(Icons.fork_right_rounded,
                          color: Color(0xFF8B5CF6), size: 20),
                    ),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'ECHO BRANCH™',
                                style: GoogleFonts.dmMono(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                  color: const Color(0xFF8B5CF6),
                                ),
                              ),
                              const Gap(8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                                ),
                                child: Text(
                                  'SPATIAL',
                                  style: GoogleFonts.dmMono(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Branching from ${widget.senderName}',
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Root message anchor card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF8B5CF6).withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.format_quote_rounded,
                        color: Color(0xFF8B5CF6), size: 18),
                    const Gap(8),
                    Expanded(
                      child: Text(
                        widget.rootMessage.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Micro-thread list
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  itemCount: _microThread.length,
                  itemBuilder: (context, index) {
                    final item = _microThread[index];
                    final isAI = item['isAI'] == true;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: isAI
                                ? const Color(0xFF00E5FF).withValues(alpha: 0.2)
                                : const Color(0xFFE91E8C).withValues(alpha: 0.2),
                            child: Icon(
                              isAI ? Icons.auto_awesome : Icons.person_rounded,
                              size: 14,
                              color: isAI
                                  ? const Color(0xFF00E5FF)
                                  : const Color(0xFFE91E8C),
                            ),
                          ),
                          const Gap(10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.05)
                                    : Colors.white,
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.1)
                                      : Colors.black12,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        item['sender'],
                                        style: GoogleFonts.outfit(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: isAI
                                              ? const Color(0xFF00E5FF)
                                              : (isDark
                                                  ? Colors.white
                                                  : Colors.black87),
                                        ),
                                      ),
                                      Text(
                                        item['time'],
                                        style: GoogleFonts.dmSans(
                                          fontSize: 10,
                                          color: Colors.white38,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Gap(4),
                                  Text(
                                    item['text'],
                                    style: GoogleFonts.dmSans(
                                      fontSize: 12,
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Input Bar for Echo Branch
              Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF070B1A) : Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: isDark ? Colors.white12 : Colors.black12,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Add to Echo Branch...',
                          hintStyle: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: isDark ? Colors.white38 : Colors.black38,
                          ),
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _addBranchNote(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send_rounded,
                          color: Color(0xFF8B5CF6)),
                      onPressed: _addBranchNote,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
