// PIGEON™ — AI / JARVIS Data Models

enum AIProvider { gemini, gpt, auto }

enum PersonaMode {
  casual('Casual', '😊', 'Friendly and conversational'),
  professional('Professional', '💼', 'Formal and structured'),
  creative('Creative', '🎨', 'Imaginative and expressive'),
  debate('Debate', '⚔️', 'Argues both sides'),
  storyteller('Storyteller', '📖', 'Collaborative narrative'),
  studyQuiz('Study/Quiz', '📚', 'Educational Q&A'),
  eli5('ELI5', '🧒', 'Explain Like I\'m 5'),
  writingAssistant('Writing Assistant', '✍️', 'Drafts, edits, rewrites');

  final String label;
  final String emoji;
  final String description;
  const PersonaMode(this.label, this.emoji, this.description);
}

class AIThread {
  final String id;
  final String threadName;
  final AIProvider provider;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime lastUsed;
  final PersonaMode personaMode;
  final String? systemPrompt;
  final List<AIMessage> messages;
  final int totalTokens;

  const AIThread({
    required this.id,
    required this.threadName,
    this.provider = AIProvider.auto,
    this.isPinned = false,
    required this.createdAt,
    required this.lastUsed,
    this.personaMode = PersonaMode.casual,
    this.systemPrompt,
    this.messages = const [],
    this.totalTokens = 0,
  });

  String get lastMessagePreview {
    if (messages.isEmpty) return 'New conversation';
    return messages.last.content.length > 60
        ? '${messages.last.content.substring(0, 60)}...'
        : messages.last.content;
  }
}

class AIMessage {
  final String id;
  final String role; // "user" | "assistant"
  final String content;
  final DateTime timestamp;
  final String? provider; // "gemini" | "gpt"
  final bool isStreaming;
  final int? feedbackRating; // 1 (thumbs up) | -1 (thumbs down) | null

  const AIMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.provider,
    this.isStreaming = false,
    this.feedbackRating,
  });

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';
}
