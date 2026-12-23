import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Direct, bring-your-own-key access to model providers. Requests go from the
/// device to the provider; PIGEON has no server in between.
enum AiProvider {
  gemini(
    'Google Gemini',
    'gemini-flash-latest',
    'https://aistudio.google.com/apikey',
  ),
  openai('OpenAI', 'gpt-4o-mini', 'https://platform.openai.com/api-keys'),
  openrouter('OpenRouter', 'openrouter/auto', 'https://openrouter.ai/keys');

  const AiProvider(this.label, this.defaultModel, this.keyUrl);
  final String label;
  final String defaultModel;
  final String keyUrl;
}

@immutable
class AiTurn {
  const AiTurn(this.isUser, this.text);
  final bool isUser;
  final String text;
}

class AiException implements Exception {
  const AiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AiClient {
  AiClient({
    required this.provider,
    required this.apiKey,
    required this.model,
    http.Client Function()? clientFactory,
  }) : _newClient = clientFactory ?? http.Client.new;

  final AiProvider provider;
  final String apiKey;
  final String model;
  final http.Client Function() _newClient;

  static const _gemini = 'https://generativelanguage.googleapis.com/v1beta';

  String get _openAiBase => provider == AiProvider.openai
      ? 'https://api.openai.com/v1'
      : 'https://openrouter.ai/api/v1';

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (provider == AiProvider.gemini)
      'x-goog-api-key': apiKey
    else
      'Authorization': 'Bearer $apiKey',
  };

  /// Gemini requires turns to alternate, so consecutive ones are merged.
  static List<AiTurn> normalize(List<AiTurn> turns) {
    final result = <AiTurn>[];
    for (final turn in turns) {
      if (turn.text.trim().isEmpty) continue;
      if (result.isNotEmpty && result.last.isUser == turn.isUser) {
        result.last = AiTurn(
          turn.isUser,
          '${result.last.text}\n\n${turn.text}',
        );
      } else {
        result.add(turn);
      }
    }
    while (result.isNotEmpty && !result.first.isUser) {
      result.removeAt(0);
    }
    return result;
  }

  http.Request _request(String system, List<AiTurn> turns) {
    final clean = normalize(turns);
    final Uri uri;
    final Object body;
    if (provider == AiProvider.gemini) {
      uri = Uri.parse('$_gemini/models/$model:streamGenerateContent?alt=sse');
      body = {
        'systemInstruction': {
          'parts': [
            {'text': system},
          ],
        },
        'contents': [
          for (final t in clean)
            {
              'role': t.isUser ? 'user' : 'model',
              'parts': [
                {'text': t.text},
              ],
            },
        ],
      };
    } else {
      uri = Uri.parse('$_openAiBase/chat/completions');
      body = {
        'model': model,
        'stream': true,
        'messages': [
          {'role': 'system', 'content': system},
          for (final t in clean)
            {'role': t.isUser ? 'user' : 'assistant', 'content': t.text},
        ],
      };
    }
    return http.Request('POST', uri)
      ..headers.addAll(_headers)
      ..body = jsonEncode(body);
  }

  /// Pulls the text out of one server-sent event payload.
  static String deltaFrom(AiProvider provider, String data) {
    final json = jsonDecode(data);
    if (json is! Map) return '';
    final error = json['error'];
    if (error != null) {
      throw AiException(
        error is Map ? '${error['message']}' : error.toString(),
      );
    }
    if (provider == AiProvider.gemini) {
      final candidates = json['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) return '';
      final parts = candidates.first['content']?['parts'] as List?;
      if (parts == null) return '';
      return [
        for (final part in parts)
          if (part['thought'] != true) part['text'] as String? ?? '',
      ].join();
    }
    final choices = json['choices'] as List?;
    if (choices == null || choices.isEmpty) return '';
    return choices.first['delta']?['content'] as String? ?? '';
  }

  static String _describe(int status, String body) {
    var detail = '';
    try {
      final decoded = jsonDecode(body);
      final error = decoded is List ? decoded.first['error'] : decoded['error'];
      detail = error is Map ? '${error['message']}' : '$error';
    } catch (_) {
      // Not JSON.
    }
    return switch (status) {
      401 || 403 => 'The API key was rejected. Check it in AI settings.',
      404 => 'That model is not available. Pick another in AI settings.',
      429 => 'The provider\'s rate limit was reached. Try again shortly.',
      _ => detail.isEmpty ? 'The provider returned error $status.' : detail,
    };
  }

  /// Emits text as it arrives. Cancelling the subscription stops the request.
  Stream<String> stream({
    required String system,
    required List<AiTurn> turns,
  }) async* {
    final client = _newClient();
    try {
      final response = await client
          .send(_request(system, turns))
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        final body = await response.stream.bytesToString();
        throw AiException(_describe(response.statusCode, body));
      }
      final lines = response.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .timeout(const Duration(seconds: 60));
      await for (final line in lines) {
        if (!line.startsWith('data:')) continue;
        final data = line.substring(5).trim();
        if (data.isEmpty || data == '[DONE]') continue;
        final delta = deltaFrom(provider, data);
        if (delta.isNotEmpty) yield delta;
      }
    } on TimeoutException {
      throw const AiException('The provider took too long to answer.');
    } on http.ClientException {
      throw const AiException(
        'Could not reach the provider. Check your connection.',
      );
    } finally {
      client.close();
    }
  }

  Future<String> complete({
    required String system,
    required String prompt,
  }) async {
    final text = await stream(
      system: system,
      turns: [AiTurn(true, prompt)],
    ).join();
    if (text.trim().isEmpty) throw const AiException('No answer was returned.');
    return text.trim();
  }

  Future<List<String>> listModels() async {
    final client = _newClient();
    try {
      final uri = provider == AiProvider.gemini
          ? Uri.parse('$_gemini/models?pageSize=200')
          : Uri.parse('$_openAiBase/models');
      final response = await client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw AiException(_describe(response.statusCode, response.body));
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final names = provider == AiProvider.gemini
          ? [
              for (final m in json['models'] as List)
                if ((m['supportedGenerationMethods'] as List? ?? []).contains(
                  'generateContent',
                ))
                  (m['name'] as String).replaceFirst('models/', ''),
            ]
          : [for (final m in json['data'] as List) m['id'] as String];
      return names..sort();
    } finally {
      client.close();
    }
  }
}
