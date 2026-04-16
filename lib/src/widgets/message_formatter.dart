import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/pigeon_colors.dart';

/// PIGEON™ — Message Formatter Widget
/// Parses markdown-style formatting and renders rich text.
///
/// Supported formatting:
/// - **bold** → bold text
/// - *italic* → italic text
/// - ~~strikethrough~~ → strikethrough
/// - `code` → inline code
/// - ```code block``` → code block
/// - > quote → quoted text
///
/// © 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.
class FormattedMessageText extends StatelessWidget {
  final String text;
  final Color textColor;
  final double fontSize;

  const FormattedMessageText({
    super.key,
    required this.text,
    required this.textColor,
    this.fontSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    // Check for code block first (```...```)
    if (text.contains('```')) {
      return _buildWithCodeBlocks(context);
    }

    // Check for quote lines (> ...)
    if (text.startsWith('>') || text.contains('\n>')) {
      return _buildWithQuotes(context);
    }

    // Inline formatting only
    return RichText(
      text: TextSpan(
        children: _parseInlineFormatting(context, text),
      ),
    );
  }

  /// Builds content with code blocks separated out
  Widget _buildWithCodeBlocks(BuildContext context) {
    final parts = text.split('```');
    final List<Widget> children = [];

    for (int i = 0; i < parts.length; i++) {
      if (i % 2 == 0) {
        // Normal text
        final normalText = parts[i].trim();
        if (normalText.isNotEmpty) {
          if (normalText.startsWith('>') || normalText.contains('\n>')) {
            children.add(_buildQuoteBlock(context, normalText));
          } else {
            children.add(RichText(
              text: TextSpan(
                children: _parseInlineFormatting(context, normalText),
              ),
            ));
          }
        }
      } else {
        // Code block
        final code = parts[i].trim();
        if (code.isNotEmpty) {
          children.add(const SizedBox(height: 6));
          children.add(_buildCodeBlock(context, code));
          children.add(const SizedBox(height: 6));
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  /// Builds content with quote lines
  Widget _buildWithQuotes(BuildContext context) {
    final lines = text.split('\n');
    final List<Widget> children = [];
    final List<String> currentBlock = [];
    bool inQuote = false;

    void flushBlock() {
      if (currentBlock.isEmpty) return;
      final content = currentBlock.join('\n').trim();
      if (content.isEmpty) {
        currentBlock.clear();
        return;
      }

      if (inQuote) {
        children.add(_buildQuoteBlock(context, content));
      } else {
        children.add(RichText(
          text: TextSpan(
            children: _parseInlineFormatting(context, content),
          ),
        ));
      }
      currentBlock.clear();
    }

    for (final line in lines) {
      final isQuoteLine = line.trimLeft().startsWith('>');
      if (isQuoteLine != inQuote && currentBlock.isNotEmpty) {
        flushBlock();
      }
      inQuote = isQuoteLine;
      currentBlock.add(isQuoteLine ? line.trimLeft().substring(1).trim() : line);
    }
    flushBlock();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  /// Code block widget with monospace font and background
  Widget _buildCodeBlock(BuildContext context, String code) {
    // Remove optional language identifier on first line
    String displayCode = code;
    final firstNewline = code.indexOf('\n');
    if (firstNewline > 0) {
      final firstLine = code.substring(0, firstNewline).trim();
      // If first line looks like a language identifier (short, no spaces)
      if (firstLine.length <= 15 && !firstLine.contains(' ')) {
        displayCode = code.substring(firstNewline + 1);
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PigeonColors.isDark(context)
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: PigeonColors.glassBorder(context),
        ),
      ),
      child: SelectableText(
        displayCode,
        style: GoogleFonts.jetBrainsMono(
          fontSize: fontSize - 2,
          color: PigeonColors.aiCyan(context),
          height: 1.5,
        ),
      ),
    );
  }

  /// Quote block widget with left border
  Widget _buildQuoteBlock(BuildContext context, String quoteText) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: PigeonColors.primaryBlue(context).withValues(alpha: 0.6),
            width: 3,
          ),
        ),
        color: PigeonColors.primaryBlue(context).withValues(alpha: 0.06),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: RichText(
        text: TextSpan(
          children: _parseInlineFormatting(context, quoteText),
          style: GoogleFonts.dmSans(
            fontSize: fontSize - 1,
            fontStyle: FontStyle.italic,
            color: PigeonColors.textSecondary(context),
            height: 1.4,
          ),
        ),
      ),
    );
  }

  /// Parses inline formatting: **bold**, *italic*, ~~strike~~, `code`
  List<TextSpan> _parseInlineFormatting(BuildContext context, String input) {
    final List<TextSpan> spans = [];
    final defaultStyle = GoogleFonts.dmSans(
      fontSize: fontSize,
      color: textColor,
      height: 1.4,
    );

    // Regular expression for inline formatting
    // Order matters: **bold** before *italic*
    final regex = RegExp(
      r'(\*\*(.+?)\*\*)'       // **bold**
      r'|(\*(.+?)\*)'           // *italic*
      r'|(~~(.+?)~~)'           // ~~strikethrough~~
      r'|(`([^`]+?)`)',         // `code`
    );

    int lastEnd = 0;
    for (final match in regex.allMatches(input)) {
      // Add text before this match
      if (match.start > lastEnd) {
        spans.add(TextSpan(
          text: input.substring(lastEnd, match.start),
          style: defaultStyle,
        ));
      }

      if (match.group(2) != null) {
        // **bold**
        spans.add(TextSpan(
          text: match.group(2),
          style: defaultStyle.copyWith(fontWeight: FontWeight.w700),
        ));
      } else if (match.group(4) != null) {
        // *italic*
        spans.add(TextSpan(
          text: match.group(4),
          style: defaultStyle.copyWith(fontStyle: FontStyle.italic),
        ));
      } else if (match.group(6) != null) {
        // ~~strikethrough~~
        spans.add(TextSpan(
          text: match.group(6),
          style: defaultStyle.copyWith(
            decoration: TextDecoration.lineThrough,
            decorationColor: textColor.withValues(alpha: 0.6),
          ),
        ));
      } else if (match.group(8) != null) {
        // `code`
        spans.add(TextSpan(
          text: ' ${match.group(8)} ',
          style: GoogleFonts.jetBrainsMono(
            fontSize: fontSize - 2,
            color: PigeonColors.aiCyan(context),
            backgroundColor: PigeonColors.isDark(context)
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.06),
          ),
        ));
      }

      lastEnd = match.end;
    }

    // Add remaining text
    if (lastEnd < input.length) {
      spans.add(TextSpan(
        text: input.substring(lastEnd),
        style: defaultStyle,
      ));
    }

    // If no matches were found, return the full text
    if (spans.isEmpty) {
      spans.add(TextSpan(text: input, style: defaultStyle));
    }

    return spans;
  }
}
