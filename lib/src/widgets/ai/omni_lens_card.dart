import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';

/// 📡 Omni-Lens Context Radar™ & Generative Cards
/// Renders structured generative glass cards for AI responses:
/// - Executive Summaries
/// - Action Item Checklists
/// - Code Blocks
/// - Interactive Mini-Polls
class OmniLensCard extends StatelessWidget {
  final String title;
  final String type; // 'summary' | 'action_items' | 'code' | 'poll'
  final List<String> items;
  final String? codeSnippet;
  final String? codeLanguage;
  final VoidCallback? onActionTap;

  const OmniLensCard({
    super.key,
    required this.title,
    required this.type,
    this.items = const [],
    this.codeSnippet,
    this.codeLanguage,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1527).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF00E5FF).withValues(alpha: 0.4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF00E5FF).withValues(alpha: 0.2),
                    ),
                    child: Icon(
                      _getHeaderIcon(),
                      color: const Color(0xFF00E5FF),
                      size: 16,
                    ),
                  ),
                  const Gap(8),
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.25),
                  border: Border.all(
                    color: const Color(0xFF8B5CF6).withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  'OMNI-LENS™',
                  style: GoogleFonts.dmMono(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: const Color(0xFF8B5CF6),
                  ),
                ),
              ),
            ],
          ),
          const Gap(12),

          // Content body
          if (type == 'code' && codeSnippet != null)
            _buildCodeBlock()
          else if (type == 'action_items')
            _buildActionItems()
          else
            _buildBulletItems(),
        ],
      ),
    );
  }

  IconData _getHeaderIcon() {
    return switch (type) {
      'action_items' => Icons.checklist_rounded,
      'code' => Icons.code_rounded,
      'poll' => Icons.poll_rounded,
      _ => Icons.radar_rounded,
    };
  }

  Widget _buildBulletItems() {
    return Column(
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 5),
                child: Icon(Icons.blur_on_rounded,
                    color: Color(0xFF00E5FF), size: 12),
              ),
              const Gap(8),
              Expanded(
                child: Text(
                  item,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActionItems() {
    return Column(
      children: items.map((item) {
        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white.withValues(alpha: 0.04),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle_outline_rounded,
                  color: Color(0xFF10B981), size: 16),
              const Gap(10),
              Expanded(
                child: Text(
                  item,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCodeBlock() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF050811),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                (codeLanguage ?? 'dart').toUpperCase(),
                style: GoogleFonts.dmMono(
                  fontSize: 10,
                  color: const Color(0xFF00E5FF),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Icon(Icons.copy_rounded, color: Colors.white38, size: 14),
            ],
          ),
          const Divider(color: Colors.white12, height: 12),
          Text(
            codeSnippet ?? '',
            style: GoogleFonts.dmMono(
              fontSize: 12,
              color: const Color(0xFFE2E8F0),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
