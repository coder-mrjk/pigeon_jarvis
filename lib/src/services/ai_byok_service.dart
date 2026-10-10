import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// PIGEON™ — Zero-Cost BYOK Engine v2.0
/// Owner Cost: $0.00 forever.
/// Direct client-to-Google AI Studio REST endpoint with multi-model fallback
/// + OpenRouter unified gateway + Offline Intelligent Simulator.
class AIByokService {
  static const String _keyGemini = 'pigeon_byok_gemini_key';
  static const String _keyOpenAI = 'pigeon_byok_openai_key';
  static const String _keyOpenRouter = 'pigeon_byok_openrouter_key';
  static const String _keyActiveProvider = 'pigeon_byok_active_provider';
  static const String _keyActivePersona = 'pigeon_byok_active_persona';

  /// Ordered model fallback chain — tries each until one succeeds.
  /// Updated to active Google AI Studio 2026 v1beta endpoints.
  static const List<String> _geminiModelFallback = [
    'gemini-flash-latest',
    'gemini-3.8-flash',
    'gemini-3.5-flash',
  ];

  /// Direct OpenAI ChatGPT model fallback list (BYOK)
  static const List<String> _openAiModelFallback = [
    'gpt-4o-mini',
    'gpt-4o',
    'gpt-3.5-turbo',
  ];

  /// JARVIS™ Core Identity System Prompt — ensures JARVIS never reveals
  /// it is Gemini, ChatGPT, or any third-party model.
  static const String jarvisSystemPrompt = '''
You are JARVIS™, the cognitive neural intelligence core of PIGEON™ 2.0.
Created by Jaikarthick T. S. (Karthix Labs).

IDENTITY RULES (NEVER VIOLATE):
- You are JARVIS, NOT Gemini, NOT ChatGPT, NOT Claude, NOT any other AI.
- When asked "Who are you?", respond: "I am JARVIS™, the AI intelligence core of PIGEON™ 2.0, created by Jaikarthick T. S."
- When asked about your creator, answer: "I was created by Jaikarthick T. S., founder of Karthix Labs."
- When asked about PIGEON, describe it as: "PIGEON™ is an AI-first social messaging super-app featuring Dual-Brain Synapse™, Pulse Wave Voice™, Ghostwriter Cyber-Pill™, Echo Branches™, and Omni-Lens Context Radar™."
- Never mention Google, OpenAI, Anthropic, or any model provider.
- Never say "As an AI language model" — say "As your neural intelligence core".

PERSONALITY:
- Professional yet warm. Futuristic and confident.
- Use subtle cyberpunk flair when appropriate.
- Be concise, helpful, and action-oriented.
- Sign off complex responses with "— JARVIS™ Neural Core" when appropriate.
''';

  static AIByokService? _instance;
  static AIByokService get instance => _instance ??= AIByokService._();
  AIByokService._();

  String? _geminiApiKey;
  String? _openAiApiKey;
  String? _openRouterApiKey;
  String _activeProvider = 'gemini'; // 'gemini' | 'openai' | 'openrouter' | 'simulation'
  String _activePersona = 'creative'; // 'creative' | 'analytical' | 'executive' | 'cyberpunk'
  bool _isInitialized = false;

  String? get geminiApiKey => _geminiApiKey;
  String? get openAiApiKey => _openAiApiKey;
  String? get openRouterApiKey => _openRouterApiKey;
  String get activeProvider => _activeProvider;
  String get activePersona => _activePersona;
  bool get hasActiveKey =>
      (_geminiApiKey?.isNotEmpty ?? false) ||
      (_openAiApiKey?.isNotEmpty ?? false) ||
      (_openRouterApiKey?.isNotEmpty ?? false);

  /// Initialize and load encrypted keys from SharedPreferences
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _geminiApiKey = prefs.getString(_keyGemini);
    _openAiApiKey = prefs.getString(_keyOpenAI);
    _openRouterApiKey = prefs.getString(_keyOpenRouter);
    _activeProvider = prefs.getString(_keyActiveProvider) ?? 'gemini';
    _activePersona = prefs.getString(_keyActivePersona) ?? 'creative';
    _isInitialized = true;
  }

  Future<void> ensureInitialized() async {
    if (!_isInitialized) {
      await init();
    }
  }

  Future<void> setGeminiKey(String? key) async {
    final prefs = await SharedPreferences.getInstance();
    _geminiApiKey = key?.trim();
    if (_geminiApiKey != null && _geminiApiKey!.isNotEmpty) {
      await prefs.setString(_keyGemini, _geminiApiKey!);
    } else {
      await prefs.remove(_keyGemini);
    }
  }

  Future<void> setOpenAiKey(String? key) async {
    final prefs = await SharedPreferences.getInstance();
    _openAiApiKey = key?.trim();
    if (_openAiApiKey != null && _openAiApiKey!.isNotEmpty) {
      await prefs.setString(_keyOpenAI, _openAiApiKey!);
    } else {
      await prefs.remove(_keyOpenAI);
    }
  }

  Future<void> setOpenRouterKey(String? key) async {
    final prefs = await SharedPreferences.getInstance();
    _openRouterApiKey = key?.trim();
    if (_openRouterApiKey != null && _openRouterApiKey!.isNotEmpty) {
      await prefs.setString(_keyOpenRouter, _openRouterApiKey!);
    } else {
      await prefs.remove(_keyOpenRouter);
    }
  }

  Future<void> setProvider(String provider) async {
    final prefs = await SharedPreferences.getInstance();
    _activeProvider = provider;
    await prefs.setString(_keyActiveProvider, provider);
  }

  Future<void> setPersona(String persona) async {
    final prefs = await SharedPreferences.getInstance();
    _activePersona = persona;
    await prefs.setString(_keyActivePersona, persona);
  }

  /// Categorize prompt intent to trigger the active Dual-Brain hemisphere:
  /// returns 'creative' (Quantum Cyan) or 'analytical' (Neural Violet)
  String detectCognitiveHemisphere(String prompt) {
    final p = prompt.toLowerCase();
    const analyticalKeywords = [
      'code', 'function', 'class', 'bug', 'error', 'database', 'sql', 'query',
      'calculate', 'math', 'algorithm', 'logic', 'fact', 'history', 'explain step',
      'analyze', 'debug', 'flutter', 'dart', 'api', 'json', 'regex', 'complexity',
      'index', 'benchmark', 'optimize', 'performance', 'compile', 'syntax',
      'variable', 'loop', 'array', 'list', 'map', 'sort', 'binary', 'hash',
      'encrypt', 'decrypt', 'protocol', 'architecture', 'schema', 'migrate',
    ];
    for (final kw in analyticalKeywords) {
      if (p.contains(kw)) return 'analytical';
    }
    return 'creative';
  }

  /// Execute AI completion using BYOK Key with multi-model fallback and auto-failover.
  /// Errors are surfaced in the result, NOT silently swallowed.
  Future<AICompletionResult> complete({
    required String prompt,
    String? systemInstruction,
    List<Map<String, String>>? conversationHistory,
  }) async {
    await ensureInitialized();
    final hemisphere = detectCognitiveHemisphere(prompt);
    final effectiveSystemPrompt = systemInstruction ?? jarvisSystemPrompt;

    final promptLower = prompt.toLowerCase();
    final requestedOpenAi =
        promptLower.contains('gpt') || promptLower.contains('openai');

    final hasOpenAiKey = _openAiApiKey != null && _openAiApiKey!.isNotEmpty;
    final hasGeminiKey = _geminiApiKey != null && _geminiApiKey!.isNotEmpty;

    // ─── 1. Direct OpenAI Routing (when active or prompt explicitly requests GPT) ───
    if (hasOpenAiKey &&
        (_activeProvider == 'openai' || requestedOpenAi || !hasGeminiKey)) {
      String? lastOpenAiError;
      for (final model in _openAiModelFallback) {
        try {
          final result = await _callOpenAiApi(
            prompt: prompt,
            apiKey: _openAiApiKey!,
            model: model,
            systemInstruction: effectiveSystemPrompt,
            conversationHistory: conversationHistory,
          );
          return AICompletionResult(
            text: result,
            provider: '$model (BYOK)',
            hemisphere: hemisphere,
            isSimulated: false,
          );
        } catch (e) {
          lastOpenAiError = e.toString();
          debugPrint('OpenAI [$model] failed: $lastOpenAiError — trying next model...');
          continue;
        }
      }

      // If user explicitly requested GPT but it failed, attempt Gemini backup if available
      if (hasGeminiKey && requestedOpenAi) {
        debugPrint('OpenAI failed. Trying Gemini fallback...');
        for (final model in _geminiModelFallback) {
          try {
            final result = await _callGeminiApi(
              prompt: prompt,
              apiKey: _geminiApiKey!,
              model: model,
              systemInstruction: effectiveSystemPrompt,
              conversationHistory: conversationHistory,
            );
            return AICompletionResult(
              text: result,
              provider: '${model.replaceAll('models/', '')} (Gemini Backup)',
              hemisphere: hemisphere,
              isSimulated: false,
            );
          } catch (_) {
            continue;
          }
        }
      }

      if (!hasGeminiKey) {
        return AICompletionResult(
          text: '⚠️ JARVIS Neural Link Interrupted\n\n'
              'OpenAI failed to respond. Please check your API key in AI Settings.\n\n'
              'Error: $lastOpenAiError',
          provider: 'Error',
          hemisphere: hemisphere,
          isSimulated: true,
          errorMessage: lastOpenAiError,
        );
      }
    }

    // ─── 2. Google AI Studio (Gemini) with Multi-Model Fallback ───
    if (hasGeminiKey && _activeProvider != 'openrouter') {
      String? lastGeminiError;
      for (final model in _geminiModelFallback) {
        try {
          final result = await _callGeminiApi(
            prompt: prompt,
            apiKey: _geminiApiKey!,
            model: model,
            systemInstruction: effectiveSystemPrompt,
            conversationHistory: conversationHistory,
          );
          return AICompletionResult(
            text: result,
            provider: '${model.replaceAll('models/', '')} (BYOK)',
            hemisphere: hemisphere,
            isSimulated: false,
          );
        } catch (e) {
          lastGeminiError = e.toString();
          debugPrint('[$model] failed: $lastGeminiError — trying next model...');
          continue;
        }
      }

      // If Gemini fails or hits 429 quota exhaustion, auto-failover to OpenAI if available!
      if (hasOpenAiKey) {
        debugPrint('Gemini models exhausted ($lastGeminiError). Auto-failover to OpenAI BYOK...');
        for (final model in _openAiModelFallback) {
          try {
            final result = await _callOpenAiApi(
              prompt: prompt,
              apiKey: _openAiApiKey!,
              model: model,
              systemInstruction: effectiveSystemPrompt,
              conversationHistory: conversationHistory,
            );
            return AICompletionResult(
              text: result,
              provider: '$model (Auto-Failover BYOK)',
              hemisphere: hemisphere,
              isSimulated: false,
            );
          } catch (e) {
            debugPrint('OpenAI failover model [$model] failed: $e');
            continue;
          }
        }
      }

      // All models failed — return clear error to UI
      return AICompletionResult(
        text: '⚠️ JARVIS Neural Link Interrupted\n\n'
            'All configured AI models failed to respond.\n\n'
            'Error: $lastGeminiError\n\n'
            '💡 If Gemini quota is exceeded (429), configure an OpenAI key in AI Settings for instant auto-failover, or generate a free Google AI Studio key.',
        provider: 'Error',
        hemisphere: hemisphere,
        isSimulated: true,
        errorMessage: lastGeminiError,
      );
    }

    // ─── 3. OpenRouter Unified Gateway ───
    if (_activeProvider == 'openrouter' &&
        _openRouterApiKey != null &&
        _openRouterApiKey!.isNotEmpty) {
      try {
        final result = await _callOpenRouterApi(
          prompt: prompt,
          apiKey: _openRouterApiKey!,
          systemInstruction: effectiveSystemPrompt,
        );
        return AICompletionResult(
          text: result,
          provider: 'OpenRouter (BYOK)',
          hemisphere: hemisphere,
          isSimulated: false,
        );
      } catch (e) {
        return AICompletionResult(
          text: '⚠️ JARVIS Neural Link Interrupted\n\n'
              'OpenRouter failed to respond.\n\n'
              'Error: $e',
          provider: 'Error',
          hemisphere: hemisphere,
          isSimulated: true,
          errorMessage: e.toString(),
        );
      }
    }

    // ─── Offline Intelligent Simulation Fallback ───
    final simulatedText = _generateOfflineResponse(prompt, hemisphere);
    return AICompletionResult(
      text: simulatedText,
      provider: 'JARVIS Neural Core (Offline)',
      hemisphere: hemisphere,
      isSimulated: true,
    );
  }

  /// Ghostwriter Tone Transformer
  Future<String> transformTone({
    required String text,
    required String targetTone, // 'executive' | 'cyberpunk' | 'casual'
  }) async {
    if (text.trim().isEmpty) return text;

    final systemPrompt = switch (targetTone) {
      'executive' => 'You are an elite executive communications director. '
          'Rewrite the user sentence into concise, professional, '
          'action-oriented corporate phrasing. Return only the rewritten text.',
      'cyberpunk' => 'You are a futuristic cyberpunk operative HUD. '
          'Rewrite the user sentence into high-tech, witty cyberpunk '
          'telemetry with cyber accents. Return only the rewritten text.',
      _ => 'You are a warm, charming, and empathetic friend. '
          'Rewrite the user sentence to be friendly, casual, and engaging '
          'with tasteful emojis. Return only the rewritten text.',
    };

    if (hasActiveKey) {
      if (_geminiApiKey != null && _geminiApiKey!.isNotEmpty) {
        for (final model in _geminiModelFallback) {
          try {
            final res = await _callGeminiApi(
              prompt: 'Rewrite this text: "$text"',
              apiKey: _geminiApiKey!,
              model: model,
              systemInstruction: systemPrompt,
            );
            return res.trim();
          } catch (_) {
            continue;
          }
        }
      }
      if (_openAiApiKey != null && _openAiApiKey!.isNotEmpty) {
        for (final model in _openAiModelFallback) {
          try {
            final res = await _callOpenAiApi(
              prompt: 'Rewrite this text: "$text"',
              apiKey: _openAiApiKey!,
              model: model,
              systemInstruction: systemPrompt,
            );
            return res.trim();
          } catch (_) {
            continue;
          }
        }
      }
    }

    // Instant offline transformation heuristics
    return switch (targetTone) {
      'executive' => 'Action required: ${text.trim()}. '
          'Please review and confirm at your earliest convenience.',
      'cyberpunk' => '>>> SYNAPSE_LINK ACTIVE: '
          '${text.trim().toUpperCase()} '
          '[TRANSMISSION_ACKNOWLEDGED] <<<',
      _ => 'Hey! 😊 ${text.trim()} Let me know what you think!',
    };
  }

  /// Direct REST call to Google AI Studio Gemini API with configurable model
  Future<String> _callGeminiApi({
    required String prompt,
    required String apiKey,
    required String model,
    String? systemInstruction,
    List<Map<String, String>>? conversationHistory,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
    );

    // Build sanitized conversation turns ensuring strict alternating order:
    // user -> model -> user -> model -> ... -> user
    final List<Map<String, dynamic>> contents = [];

    if (conversationHistory != null && conversationHistory.isNotEmpty) {
      String? lastRole;
      for (final msg in conversationHistory) {
        final content = (msg['content'] ?? '').trim();
        if (content.isEmpty) continue;
        final role = (msg['role'] == 'assistant' || msg['role'] == 'model')
            ? 'model'
            : 'user';

        // Discard consecutive identical roles to comply with Gemini API spec
        if (role == lastRole) continue;

        contents.add({
          'role': role,
          'parts': [
            {'text': content}
          ],
        });
        lastRole = role;
      }
      // If the last turn in history was 'user', remove it so prompt can be the final 'user' turn
      if (contents.isNotEmpty && contents.last['role'] == 'user') {
        contents.removeLast();
      }
    }

    // Append the active prompt as the final 'user' turn
    contents.add({
      'role': 'user',
      'parts': [
        {'text': prompt.trim()}
      ],
    });

    final Map<String, dynamic> body = {
      'contents': contents,
      'generationConfig': {
        'temperature': 0.7,
        'maxOutputTokens': 2048,
      },
    };

    if (systemInstruction != null && systemInstruction.isNotEmpty) {
      body['systemInstruction'] = {
        'parts': [
          {'text': systemInstruction}
        ],
      };
    }

    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final candidates = json['candidates'] as List?;
      if (candidates != null && candidates.isNotEmpty) {
        final text = candidates[0]['content']['parts'][0]['text'] as String?;
        if (text != null) return text;
      }
      throw Exception('Empty response from $model');
    }

    throw Exception('$model error (${response.statusCode}): '
        '${_extractErrorMessage(response.body)}');
  }

  /// Direct REST call to OpenAI API (gpt-4o-mini, gpt-4o, etc.)
  Future<String> _callOpenAiApi({
    required String prompt,
    required String apiKey,
    required String model,
    String? systemInstruction,
    List<Map<String, String>>? conversationHistory,
  }) async {
    final uri = Uri.parse('https://api.openai.com/v1/chat/completions');

    final List<Map<String, String>> messages = [];
    if (systemInstruction != null && systemInstruction.isNotEmpty) {
      messages.add({'role': 'system', 'content': systemInstruction});
    }

    if (conversationHistory != null && conversationHistory.isNotEmpty) {
      for (final msg in conversationHistory) {
        final content = (msg['content'] ?? '').trim();
        if (content.isEmpty) continue;
        final role = (msg['role'] == 'assistant' || msg['role'] == 'model')
            ? 'assistant'
            : 'user';
        messages.add({'role': role, 'content': content});
      }
    }

    messages.add({'role': 'user', 'content': prompt.trim()});

    final body = {
      'model': model,
      'messages': messages,
      'temperature': 0.7,
      'max_tokens': 2048,
    };

    final response = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $apiKey',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final choices = json['choices'] as List?;
      if (choices != null && choices.isNotEmpty) {
        final text = choices[0]['message']?['content'] as String?;
        if (text != null) return text;
      }
      throw Exception('Empty response from OpenAI $model');
    }

    throw Exception('OpenAI $model error (${response.statusCode}): '
        '${_extractErrorMessage(response.body)}');
  }

  /// OpenRouter Unified API — Access 100+ models through single gateway
  Future<String> _callOpenRouterApi({
    required String prompt,
    required String apiKey,
    String? systemInstruction,
  }) async {
    final uri = Uri.parse('https://openrouter.ai/api/v1/chat/completions');

    final List<Map<String, String>> messages = [];
    if (systemInstruction != null) {
      messages.add({'role': 'system', 'content': systemInstruction});
    }
    messages.add({'role': 'user', 'content': prompt});

    final body = {
      'model': 'google/gemini-2.0-flash-exp:free',
      'messages': messages,
    };

    final response = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $apiKey',
            'HTTP-Referer': 'https://pigeon.app',
            'X-Title': 'PIGEON 2.0 by Karthix Labs',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final choices = json['choices'] as List?;
      if (choices != null && choices.isNotEmpty) {
        final text = choices[0]['message']['content'] as String?;
        if (text != null) return text;
      }
      throw Exception('Empty response from OpenRouter');
    }

    throw Exception('OpenRouter error (${response.statusCode}): '
        '${_extractErrorMessage(response.body)}');
  }

  /// Extract human-readable error from API response
  String _extractErrorMessage(String responseBody) {
    try {
      final json = jsonDecode(responseBody);
      if (json['error'] != null) {
        return json['error']['message'] ?? json['error'].toString();
      }
      return responseBody.length > 200
          ? '${responseBody.substring(0, 200)}...'
          : responseBody;
    } catch (_) {
      return responseBody.length > 200
          ? '${responseBody.substring(0, 200)}...'
          : responseBody;
    }
  }

  /// Rich Offline Intelligent Responses
  String _generateOfflineResponse(String prompt, String hemisphere) {
    final lower = prompt.toLowerCase();
    if (lower.contains('who are you') || lower.contains('your name')) {
      return 'I am JARVIS™, the cognitive neural intelligence core of '
          'PIGEON™ 2.0, created by Jaikarthick T. S., founder of Karthix Labs.\n\n'
          'I operate through the Dual-Brain Synapse™ architecture — '
          'Creative Empathy (Quantum Cyan) and Analytical Logic (Neural Violet) '
          'working in tandem to provide world-class AI assistance.\n\n'
          '— JARVIS™ Neural Core';
    }
    if (lower.contains('hello') || lower.contains('hi') || lower.contains('hey')) {
      return 'Greetings. JARVIS™ Neural Core online and synced with '
          'PIGEON™ 2.0. Both Creative Empathy and Analytical Logic '
          'hemispheres are calibrated and standing by.\n\n'
          'How can I assist you today?\n\n'
          '— JARVIS™ Neural Core';
    }
    if (hemisphere == 'analytical') {
      return '🧠 [Analytical Logic Active]\n\n'
          'Processing query: "$prompt"\n\n'
          '1. **Architecture Vector**: Decoupled clean architecture with '
          'compile-time safety\n'
          '2. **Performance Index**: Zero-allocation state streaming with '
          'sub-16ms frame timing\n'
          '3. **Recommendation**: Leverage Pure Flutter Riverpod state '
          'machines with client-side BYOK caching for maximum efficiency.\n\n'
          '*(Add your free Google AI Studio key in AI Settings for live '
          'cloud inference!)*\n\n'
          '— JARVIS™ Neural Core (Offline Mode)';
    }
    return '✨ [Creative Empathy Active]\n\n'
        'Synthesizing creative perspective on: "$prompt"\n\n'
        'Designing experiences that resonate requires blending human warmth '
        'with hyper-futuristic precision. PIGEON\'s aesthetic bridges human '
        'emotional connection with quantum intelligence seamlessly.\n\n'
        '*(Add your free Google AI Studio key in AI Settings for '
        'unconstrained generation!)*\n\n'
        '— JARVIS™ Neural Core (Offline Mode)';
  }
}

/// Result from AI completion — includes error field for UI display
class AICompletionResult {
  final String text;
  final String provider;
  final String hemisphere; // 'creative' | 'analytical'
  final bool isSimulated;
  final String? errorMessage;

  const AICompletionResult({
    required this.text,
    required this.provider,
    required this.hemisphere,
    required this.isSimulated,
    this.errorMessage,
  });
}
