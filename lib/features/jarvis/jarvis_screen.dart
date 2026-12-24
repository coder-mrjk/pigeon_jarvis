import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../ai/ai_client.dart';
import '../../ai/assistant.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../shell/app_shell.dart';
import 'portal.dart';

/// JARVIS: saved conversations with streaming answers.
class JarvisScreen extends ConsumerStatefulWidget {
  const JarvisScreen({super.key});

  @override
  ConsumerState<JarvisScreen> createState() => _JarvisScreenState();
}

class _JarvisScreenState extends ConsumerState<JarvisScreen> {
  final _input = TextEditingController();
  String? _threadId;
  Stream<List<AiTurn>>? _turns;
  StreamSubscription<String>? _reply;
  String _partial = '';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reply?.cancel();
    _input.dispose();
    super.dispose();
  }

  void _openThread(String? id) {
    _reply?.cancel();
    setState(() {
      _threadId = id;
      _turns = id == null
          ? null
          : ref.read(aiThreadRepoProvider).watchTurns(id);
      _partial = '';
      _busy = false;
      _error = null;
    });
  }

  Future<void> _send([String? preset]) async {
    final prompt = (preset ?? _input.text).trim();
    if (prompt.isEmpty || _busy) return;
    if (!ref.read(aiSettingsProvider).isReady) {
      context.push('/settings/jarvis');
      return;
    }
    final repo = ref.read(aiThreadRepoProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    await guard(context, () async {
      var id = _threadId;
      if (id == null) {
        id = await repo.create(prompt);
        _threadId = id;
        _turns = repo.watchTurns(id);
      }
      _input.clear();
      await repo.add(id, AiTurn(true, prompt));
      await _generate(id);
    });
    if (mounted && _reply == null) setState(() => _busy = false);
  }

  Future<void> _generate(String id) async {
    final settings = ref.read(aiSettingsProvider);
    final client = settings.client();
    if (client == null) throw Exception('Add an AI key in settings first.');
    final repo = ref.read(aiThreadRepoProvider);
    final history = await repo.watchTurns(id).first;
    if (!mounted || _threadId != id) return;
    setState(() {
      _busy = true;
      _partial = '';
    });
    final recent = history.length > 30
        ? history.sublist(history.length - 30)
        : history;
    _reply = client
        .stream(system: settings.systemPrompt, turns: recent)
        .listen(
          (delta) => setState(() => _partial += delta),
          onError: (Object e) {
            _reply = null;
            setState(() {
              _busy = false;
              _error = friendlyError(e);
            });
          },
          onDone: () => _finish(id),
          cancelOnError: true,
        );
  }

  Future<void> _finish(String id) async {
    _reply = null;
    final text = _partial;
    if (text.trim().isNotEmpty) {
      await ref.read(aiThreadRepoProvider).add(id, AiTurn(false, text));
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _partial = '';
        if (text.trim().isEmpty) _error = 'No answer was returned.';
      });
    }
  }

  /// Keeps whatever had arrived.
  Future<void> _stop() async {
    await _reply?.cancel();
    if (_threadId != null) await _finish(_threadId!);
  }

  Future<void> _regenerate() async {
    final id = _threadId;
    if (id == null || _busy) return;
    await guard(context, () async {
      await ref.read(aiThreadRepoProvider).removeLast(id);
      await _generate(id);
    });
  }

  /// [ref] belongs to the widget that shows the list, so that one rebuilds.
  Widget _history(
    BuildContext context,
    WidgetRef ref, {
    VoidCallback? onPicked,
  }) {
    final threads = ref.watch(aiThreadsProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(Space4.m),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                _openThread(null);
                onPicked?.call();
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('New chat'),
            ),
          ),
        ),
        Expanded(
          child: AsyncView(
            value: threads,
            builder: (list) => ListView(
              children: [
                for (final thread in list)
                  ListTile(
                    selected: thread.id == _threadId,
                    title: Text(
                      thread.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(timeAgo(thread.updatedAt)),
                    onTap: () {
                      _openThread(thread.id);
                      onPicked?.call();
                    },
                    trailing: IconButton(
                      tooltip: 'Delete conversation',
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () async {
                        if (!await confirm(
                              context,
                              title: 'Delete conversation?',
                              message: thread.title,
                            ) ||
                            !context.mounted) {
                          return;
                        }
                        if (thread.id == _threadId) _openThread(null);
                        await guard(
                          context,
                          () =>
                              ref.read(aiThreadRepoProvider).delete(thread.id),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final settings = ref.watch(aiSettingsProvider);
    final wide = MediaQuery.sizeOf(context).width >= wideBreakpoint;

    final conversation = Column(
      children: [
        Expanded(
          child: _threadId == null
              ? _Welcome(
                  ready: settings.isReady,
                  loaded: settings.loaded,
                  onPrompt: _send,
                )
              : StreamBuilder<List<AiTurn>>(
                  stream: _turns,
                  builder: (context, snap) {
                    final turns = snap.data ?? const <AiTurn>[];
                    final live = _busy && (turns.isEmpty || turns.last.isUser);
                    final items = [
                      ...turns,
                      if (live)
                        AiTurn(false, _partial.isEmpty ? '…' : _partial),
                    ];
                    return ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(Space4.l),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final turn = items[items.length - 1 - i];
                        return Centered(
                          maxWidth: 760,
                          child: _Turn(
                            turn: turn,
                            onRegenerate: i == 0 && !turn.isUser && !_busy
                                ? _regenerate
                                : null,
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space4.l),
            child: Row(
              children: [
                Icon(Icons.error_outline_rounded, color: t.danger),
                const SizedBox(width: Space4.s),
                Expanded(
                  child: Text(_error!, style: TextStyle(color: t.danger)),
                ),
                TextButton(
                  onPressed: _threadId == null
                      ? null
                      : () {
                          setState(() => _error = null);
                          guard(context, () => _generate(_threadId!));
                        },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        Centered(
          maxWidth: 760,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              Space4.m,
              Space4.s,
              Space4.m,
              wide ? Space4.m : MediaQuery.paddingOf(context).bottom + Space4.s,
            ),
            child: Glass(
              radius: Radii.l,
              padding: const EdgeInsets.all(Space4.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: CallbackShortcuts(
                      bindings: {
                        const SingleActivator(LogicalKeyboardKey.enter): _send,
                      },
                      child: TextField(
                        controller: _input,
                        minLines: 1,
                        maxLines: 6,
                        decoration: const InputDecoration(
                          hintText: 'Ask JARVIS anything',
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: t.ai,
                      foregroundColor: t.background,
                    ),
                    tooltip: _busy ? 'Stop' : 'Send',
                    onPressed: _busy ? _stop : _send,
                    icon: Icon(
                      _busy ? Icons.stop_rounded : Icons.arrow_upward_rounded,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    return WarpPortal(
      child: Scaffold(
        appBar: AppBar(
          title: ShaderMask(
            shaderCallback: (r) =>
                (Theme.of(context).brightness == Brightness.dark
                        ? Tokens.aiGradient
                        : LinearGradient(colors: [t.ai, t.aiViolet]))
                    .createShader(r),
            child: Text(
              'JARVIS',
              style: context.type.titleLarge?.copyWith(
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
          ),
          leading: wide
              ? null
              : IconButton(
                  tooltip: 'Conversations',
                  icon: const Icon(Icons.history_rounded),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    useRootNavigator: true,
                    builder: (sheet) => Consumer(
                      builder: (_, sheetRef, _) => _history(
                        context,
                        sheetRef,
                        onPicked: () => Navigator.pop(sheet),
                      ),
                    ),
                  ),
                ),
          actions: [
            IconButton(
              tooltip: 'New chat',
              icon: const Icon(Icons.add_comment_outlined),
              onPressed: () => _openThread(null),
            ),
            IconButton(
              tooltip: 'Jarvis settings',
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => context.push('/settings/jarvis'),
            ),
          ],
        ),
        body: wide
            ? Row(
                children: [
                  SizedBox(width: 280, child: _history(context, ref)),
                  const VerticalDivider(width: 1),
                  Expanded(child: conversation),
                ],
              )
            : conversation,
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({
    required this.ready,
    required this.loaded,
    required this.onPrompt,
  });
  final bool ready;
  final bool loaded;
  final ValueChanged<String> onPrompt;

  static const _prompts = [
    'Plan my day in five steps',
    'Explain something hard simply',
    'Write a caption for a sunset photo',
    'Help me fix a bug',
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (loaded && !ready) {
      return EmptyState(
        icon: Icons.key_rounded,
        title: 'Connect JARVIS',
        message:
            'Add your own API key. Google AI Studio offers a free one. The key stays on this device.',
        actionLabel: 'Add a key',
        onAction: () => context.push('/settings/jarvis'),
      );
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space4.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: Tokens.aiGradient,
              ),
              child: Icon(
                Icons.auto_awesome,
                size: 44,
                color: Tokens.dark.background,
              ),
            ),
            const SizedBox(height: Space4.xl),
            Text('How can I help?', style: context.type.headlineSmall),
            const SizedBox(height: Space4.xl),
            Wrap(
              spacing: Space4.s,
              runSpacing: Space4.s,
              alignment: WrapAlignment.center,
              children: [
                for (final p in _prompts)
                  ActionChip(
                    avatar: Icon(Icons.bolt_rounded, size: 16, color: t.ai),
                    label: Text(p),
                    onPressed: () => onPrompt(p),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Turn extends StatelessWidget {
  const _Turn({required this.turn, this.onRegenerate});
  final AiTurn turn;
  final VoidCallback? onRegenerate;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (turn.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(top: Space4.m, left: 48),
          padding: const EdgeInsets.symmetric(
            horizontal: Space4.l,
            vertical: Space4.m,
          ),
          decoration: BoxDecoration(
            color: t.surfaceHigh,
            borderRadius: BorderRadius.circular(Radii.m),
          ),
          child: CopyableText(turn.text, style: context.type.bodyLarge),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: Space4.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectionArea(
            child: MarkdownBody(
              data: turn.text,
              styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                  .copyWith(
                    p: context.type.bodyLarge,
                    codeblockDecoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: BorderRadius.circular(Radii.s),
                      border: Border.all(color: t.outline),
                    ),
                    code: context.type.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                      backgroundColor: Colors.transparent,
                    ),
                  ),
            ),
          ),
          Row(
            children: [
              IconButton(
                tooltip: 'Copy',
                iconSize: 18,
                icon: const Icon(Icons.copy_rounded),
                onPressed: () => copyText(context, turn.text),
              ),
              if (onRegenerate != null)
                IconButton(
                  tooltip: 'Try again',
                  iconSize: 18,
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: onRegenerate,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
