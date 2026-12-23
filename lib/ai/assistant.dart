import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/key_store.dart';
import '../data/models.dart';
import '../data/providers.dart';
import 'ai_client.dart';

enum AiPersona {
  balanced('Balanced', 'Be clear, warm and to the point.'),
  friend('Friendly', 'Be casual and encouraging, like a good friend.'),
  analyst('Analyst', 'Be precise and structured. Show your reasoning briefly.'),
  coder(
    'Coder',
    'You are helping a programmer. Prefer working code and exact terms.',
  );

  const AiPersona(this.label, this.instruction);
  final String label;
  final String instruction;
}

@immutable
class AiSettings {
  const AiSettings({
    this.provider = AiProvider.gemini,
    this.keys = const {},
    this.models = const {},
    this.persona = AiPersona.balanced,
    this.memory = '',
    this.loaded = false,
  });

  final AiProvider provider;
  final Map<AiProvider, String> keys;
  final Map<AiProvider, String> models;
  final AiPersona persona;

  /// Facts the user wrote for JARVIS to remember. Stays on this device.
  final String memory;
  final bool loaded;

  String get model => models[provider] ?? provider.defaultModel;
  bool get isReady => (keys[provider] ?? '').isNotEmpty;

  AiClient? client() => isReady
      ? AiClient(provider: provider, apiKey: keys[provider]!, model: model)
      : null;

  String get systemPrompt => [
    'You are JARVIS™, the assistant inside the PIGEON™ app, created by '
        'Jaikarthick T. S. of Karthix Labs. Introduce yourself that way if '
        'asked who you are. If asked which model powers you, say the user '
        'chose the provider in AI settings and can see it there.',
    persona.instruction,
    'Reply in the language the user writes in. Use Markdown when it helps.',
    if (memory.trim().isNotEmpty)
      'What the user asked you to remember:\n$memory',
  ].join('\n\n');

  AiSettings copyWith({
    AiProvider? provider,
    Map<AiProvider, String>? keys,
    Map<AiProvider, String>? models,
    AiPersona? persona,
    String? memory,
  }) => AiSettings(
    provider: provider ?? this.provider,
    keys: keys ?? this.keys,
    models: models ?? this.models,
    persona: persona ?? this.persona,
    memory: memory ?? this.memory,
    loaded: true,
  );
}

/// API keys live only in secure device storage. They are never uploaded.
class AiSettingsController extends Notifier<AiSettings> {
  KeyStore get _store => ref.read(keyStoreProvider);

  /// Settings are per account, so a second user of the device never sees or
  /// spends the first user's API key.
  String _prefix = '';

  @override
  AiSettings build() {
    _prefix = 'ai_${ref.watch(uidProvider)}_';
    _load(_prefix);
    return const AiSettings();
  }

  Future<void> _load(String prefix) async {
    try {
      final keys = <AiProvider, String>{};
      final models = <AiProvider, String>{};
      for (final p in AiProvider.values) {
        final key = await _store.read('${prefix}key_${p.name}');
        final model = await _store.read('${prefix}model_${p.name}');
        if (key != null) keys[p] = key;
        if (model != null) models[p] = model;
      }
      final provider = await _store.read('${prefix}provider');
      final persona = await _store.read('${prefix}persona');
      final memory = await _store.read('${prefix}memory') ?? '';
      if (prefix != _prefix) return; // Another account signed in meanwhile.
      state = AiSettings(
        provider: AiProvider.values.asNameMap()[provider] ?? AiProvider.gemini,
        persona: AiPersona.values.asNameMap()[persona] ?? AiPersona.balanced,
        memory: memory,
        keys: keys,
        models: models,
        loaded: true,
      );
    } catch (e) {
      debugPrint('Could not load AI settings: $e');
      state = const AiSettings(loaded: true);
    }
  }

  Future<void> setProvider(AiProvider p) async {
    state = state.copyWith(provider: p);
    await _store.write('${_prefix}provider', p.name);
  }

  Future<void> setKey(AiProvider p, String value) async {
    state = state.copyWith(keys: {...state.keys, p: value.trim()});
    await _store.write('${_prefix}key_${p.name}', value.trim());
  }

  Future<void> setModel(AiProvider p, String value) async {
    state = state.copyWith(models: {...state.models, p: value});
    await _store.write('${_prefix}model_${p.name}', value);
  }

  Future<void> setPersona(AiPersona p) async {
    state = state.copyWith(persona: p);
    await _store.write('${_prefix}persona', p.name);
  }

  Future<void> setMemory(String value) async {
    state = state.copyWith(memory: value);
    await _store.write('${_prefix}memory', value);
  }
}

final aiSettingsProvider = NotifierProvider<AiSettingsController, AiSettings>(
  AiSettingsController.new,
);

// ─── Saved conversations ────────────────────────────────────

@immutable
class AiThread {
  const AiThread(this.id, this.title, this.updatedAt);
  final String id;
  final String title;
  final DateTime updatedAt;
}

class AiThreadRepo {
  AiThreadRepo(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  CollectionReference<Json> get _threads =>
      _db.collection('users').doc(_uid).collection('aiThreads');

  Stream<List<AiThread>> watchThreads() => _threads
      .orderBy('updatedAt', descending: true)
      .limit(50)
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            AiThread(
              d.id,
              d.data()['title'] as String? ?? 'Chat',
              timeOf(d.data()['updatedAt']),
            ),
        ],
      );

  Future<String> create(String firstPrompt) async {
    final title = firstPrompt.replaceAll('\n', ' ').trim();
    final ref = _threads.doc();
    await ref.set({
      'title': title.length > 48 ? '${title.substring(0, 48)}…' : title,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Stream<List<AiTurn>> watchTurns(String threadId) => _threads
      .doc(threadId)
      .collection('messages')
      .orderBy('order')
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            AiTurn(
              d.data()['isUser'] == true,
              d.data()['text'] as String? ?? '',
            ),
        ],
      );

  Future<void> add(String threadId, AiTurn turn) async {
    await _threads.doc(threadId).collection('messages').add({
      'isUser': turn.isUser,
      'text': turn.text,
      'order': DateTime.now().microsecondsSinceEpoch,
    });
    await _threads.doc(threadId).update({
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeLast(String threadId) async {
    final snap = await _threads
        .doc(threadId)
        .collection('messages')
        .orderBy('order', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isNotEmpty) await snap.docs.first.reference.delete();
  }

  Future<void> delete(String threadId) async {
    final snap = await _threads.doc(threadId).collection('messages').get();
    for (var i = 0; i < snap.docs.length; i += 400) {
      final batch = _db.batch();
      for (final doc in snap.docs.skip(i).take(400)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
    await _threads.doc(threadId).delete();
  }
}

final aiThreadRepoProvider = Provider(
  (ref) => AiThreadRepo(ref.watch(firestoreProvider), ref.watch(uidProvider)),
);
final aiThreadsProvider = StreamProvider<List<AiThread>>(
  (ref) => ref.watch(aiThreadRepoProvider).watchThreads(),
);
