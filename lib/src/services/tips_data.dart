import 'dart:math';

/// PIGEON™ — Tips & Did You Know Database
/// Centralized tips for loading screen, in-app overlays, and profile tips.
///
/// © 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.

enum TipCategory { didYouKnow, tip, shortcut, feature, funFact }

class PigeonTip {
  final String text;
  final String emoji;
  final TipCategory category;

  const PigeonTip({
    required this.text,
    required this.emoji,
    required this.category,
  });
}

class TipsData {
  static final _random = Random();

  static const List<PigeonTip> allTips = [
    // ─── Did You Know? ───────────────────────────
    PigeonTip(
      text: 'PIGEON runs on 6 platforms — Android, iOS, Web, Windows, macOS, and Linux — from a single codebase!',
      emoji: '📱',
      category: TipCategory.didYouKnow,
    ),
    PigeonTip(
      text: 'PIGEON was built entirely by a single 14-year-old developer from India.',
      emoji: '🇮🇳',
      category: TipCategory.didYouKnow,
    ),
    PigeonTip(
      text: 'JARVIS AI is powered by YOUR API keys — PIGEON never pays for AI, and you get unlimited usage!',
      emoji: '🔑',
      category: TipCategory.didYouKnow,
    ),
    PigeonTip(
      text: 'Unlike WhatsApp, PIGEON doesn\'t require QR scanning — just login on any device and everything syncs instantly!',
      emoji: '🔗',
      category: TipCategory.didYouKnow,
    ),
    PigeonTip(
      text: 'PIGEON has over 200 features built in at launch — more than most messaging apps!',
      emoji: '🚀',
      category: TipCategory.didYouKnow,
    ),
    PigeonTip(
      text: 'The PIGEON Glass Design System is inspired by Apple\'s Tahoe design language with glassmorphism effects.',
      emoji: '🎨',
      category: TipCategory.didYouKnow,
    ),
    PigeonTip(
      text: 'Each PIGEON version is named after a real pigeon breed — current version "Fantail" is PV-2.5!',
      emoji: '🕊️',
      category: TipCategory.didYouKnow,
    ),
    PigeonTip(
      text: 'Your AI API keys are AES-256 encrypted — the same standard used by banks and governments.',
      emoji: '🔐',
      category: TipCategory.didYouKnow,
    ),
    PigeonTip(
      text: 'PIGEON will never show ads, sell your data, or put essential features behind a paywall. Ever.',
      emoji: '🚫',
      category: TipCategory.didYouKnow,
    ),
    PigeonTip(
      text: 'JARVIS has 8 AI persona modes — from Casual to Professional, Creative to Debate!',
      emoji: '🤖',
      category: TipCategory.didYouKnow,
    ),
    PigeonTip(
      text: 'PIGEON supports communities with nested sub-groups — like Discord, but simpler and AI-powered.',
      emoji: '👥',
      category: TipCategory.didYouKnow,
    ),
    PigeonTip(
      text: 'The name PIGEON was chosen because pigeons are history\'s original messengers — now supercharged with AI!',
      emoji: '📬',
      category: TipCategory.didYouKnow,
    ),

    // ─── Tips ───────────────────────────
    PigeonTip(
      text: 'Type @JarvisAI in any chat to get instant AI-powered responses right in the conversation!',
      emoji: '💡',
      category: TipCategory.tip,
    ),
    PigeonTip(
      text: 'You can switch between Light, Dark, and AMOLED themes from the Profile screen.',
      emoji: '🌗',
      category: TipCategory.tip,
    ),
    PigeonTip(
      text: 'Long-press any message to react, reply, pin, star, or forward it.',
      emoji: '👆',
      category: TipCategory.tip,
    ),
    PigeonTip(
      text: 'Use the Linked Devices feature to see all your active sessions and remotely log out any device.',
      emoji: '📲',
      category: TipCategory.tip,
    ),
    PigeonTip(
      text: 'Set your profile to Private to require follow requests before others can message you.',
      emoji: '🔒',
      category: TipCategory.tip,
    ),
    PigeonTip(
      text: 'Leave a Note on your profile — it appears above your avatar for all your friends to see!',
      emoji: '📝',
      category: TipCategory.tip,
    ),
    PigeonTip(
      text: 'Get your free Gemini API key at aistudio.google.com and add it in Settings → AI Keys.',
      emoji: '🧠',
      category: TipCategory.tip,
    ),
    PigeonTip(
      text: 'Use the search bar on the home screen to find chats, people, and messages instantly.',
      emoji: '🔍',
      category: TipCategory.tip,
    ),
    PigeonTip(
      text: 'Invite friends by sharing your profile QR code or your @username link.',
      emoji: '🔗',
      category: TipCategory.tip,
    ),
    PigeonTip(
      text: 'Report bugs and feedback via Profile → Report Bug — the developer gets notified instantly!',
      emoji: '🐛',
      category: TipCategory.tip,
    ),

    // ─── Keyboard Shortcuts ───────────────────────────
    PigeonTip(
      text: 'Press Enter to send a message. Use Shift+Enter to add a new line.',
      emoji: '⌨️',
      category: TipCategory.shortcut,
    ),
    PigeonTip(
      text: 'Press Escape to close the emoji picker or dismiss popups.',
      emoji: '⎋',
      category: TipCategory.shortcut,
    ),
    PigeonTip(
      text: 'Use Tab to navigate between input fields in forms.',
      emoji: '⇥',
      category: TipCategory.shortcut,
    ),

    // ─── Feature Highlights ───────────────────────────
    PigeonTip(
      text: 'Format your messages with **bold**, *italic*, ~~strikethrough~~, and `code` — just like Markdown!',
      emoji: '✨',
      category: TipCategory.feature,
    ),
    PigeonTip(
      text: 'Create groups with Creator/Admin/Member roles and manage permissions for each member.',
      emoji: '👑',
      category: TipCategory.feature,
    ),
    PigeonTip(
      text: 'PIGEON supports message reactions — react to any message with your favorite emoji!',
      emoji: '❤️',
      category: TipCategory.feature,
    ),
    PigeonTip(
      text: 'Real-time typing indicators show when your friends are composing a message.',
      emoji: '💬',
      category: TipCategory.feature,
    ),
    PigeonTip(
      text: 'Message delivery status: Sent ✓ → Delivered ✓✓ → Read (blue ✓✓) — just like WhatsApp!',
      emoji: '✅',
      category: TipCategory.feature,
    ),
    PigeonTip(
      text: 'Switch between "All" and "Unread" chat filters on the home screen to find unread messages quickly.',
      emoji: '📩',
      category: TipCategory.feature,
    ),
    PigeonTip(
      text: 'Your chats sync across all devices instantly — no QR code, no manual transfers, just seamless sync.',
      emoji: '🔄',
      category: TipCategory.feature,
    ),

    // ─── Fun Facts ───────────────────────────
    PigeonTip(
      text: 'The PIGEON codebase has over 50,000 lines of Dart code — all written by one developer!',
      emoji: '📊',
      category: TipCategory.funFact,
    ),
    PigeonTip(
      text: 'PIGEON uses spring-physics animations for buttery-smooth 60fps transitions.',
      emoji: '🎬',
      category: TipCategory.funFact,
    ),
    PigeonTip(
      text: 'The color palette includes PIGEON Blue (#5B9CF5) and PIGEON Rose (#F48FB1) — carefully curated!',
      emoji: '🎨',
      category: TipCategory.funFact,
    ),
    PigeonTip(
      text: 'PIGEON uses Outfit font for headings and DM Sans for body text — premium Google Fonts typography.',
      emoji: '🔤',
      category: TipCategory.funFact,
    ),
    PigeonTip(
      text: 'Every PIGEON UI surface uses backdrop blur with glassmorphism — like looking through frosted glass!',
      emoji: '🪟',
      category: TipCategory.funFact,
    ),
    PigeonTip(
      text: 'PIGEON development started as a passion project and evolved into a full production-grade super-app!',
      emoji: '⚡',
      category: TipCategory.funFact,
    ),
  ];

  /// Get a random tip
  static PigeonTip getRandomTip() {
    return allTips[_random.nextInt(allTips.length)];
  }

  /// Get a random tip from a specific category
  static PigeonTip getRandomTipFromCategory(TipCategory category) {
    final filtered = allTips.where((t) => t.category == category).toList();
    if (filtered.isEmpty) return getRandomTip();
    return filtered[_random.nextInt(filtered.length)];
  }

  /// Get the category label
  static String getCategoryLabel(TipCategory category) {
    switch (category) {
      case TipCategory.didYouKnow:
        return 'DID YOU KNOW?';
      case TipCategory.tip:
        return 'TIP';
      case TipCategory.shortcut:
        return 'SHORTCUT';
      case TipCategory.feature:
        return 'FEATURE';
      case TipCategory.funFact:
        return 'FUN FACT';
    }
  }

  /// Get the category color index for PigeonColors usage
  static int getCategoryColorIndex(TipCategory category) {
    switch (category) {
      case TipCategory.didYouKnow:
        return 0; // primaryBlue
      case TipCategory.tip:
        return 1; // green
      case TipCategory.shortcut:
        return 2; // violet
      case TipCategory.feature:
        return 3; // accentPink
      case TipCategory.funFact:
        return 4; // amber
    }
  }
}
