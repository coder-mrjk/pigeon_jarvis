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
import '../../data/chat_repo.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/user_repo.dart';
import 'composer.dart';
import 'message_bubble.dart';
import 'poll_sheet.dart';

const reactionEmojis = ['❤️', '👍', '😂', '😮', '😢', '🔥'];
final _mention = RegExp(r'@jarvis(ai)?\b', caseSensitive: false);

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.chatId, this.embedded = false});
  final String chatId;

  /// Shown beside the chat list, so there is nothing to go back to.
  final bool embedded;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _text = TextEditingController();
  final _composerFocus = FocusNode();
  final _scroll = ScrollController();
  Stream<List<Message>>? _stream;
  String _streamKey = '';
  int _limit = 40;
  Message? _replyTo;
  Message? _editing;
  Timer? _typingStop;
  Timer? _refresh;
  bool _typing = false;
  bool _jarvisBusy = false;
  bool _jarvisAllowed = false;
  DateTime? _markedUpTo;
  late final ChatRepo _repo;
  late final UserRepo _users;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(chatRepoProvider);
    _users = ref.read(userRepoProvider);
    _scroll.addListener(_loadOlder);
    // Re-evaluates typing indicators and disappearing messages.
    _refresh = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _typingStop?.cancel();
    _refresh?.cancel();
    if (_typing) _repo.setTyping(widget.chatId, false).ignore();
    _text.dispose();
    _composerFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _loadOlder() {
    if (_hasOlder &&
        _scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
      _hasOlder = false;
      setState(() => _limit += 40);
    }
  }

  /// The last page came back full, so there is probably another one.
  bool _hasOlder = false;

  Stream<List<Message>> _messages(Chat chat) {
    // Resubscribe when keys change, so newly readable messages decrypt.
    final key = '${chat.epoch}/$_limit';
    if (key != _streamKey) {
      _streamKey = key;
      _stream = _repo.watchMessages(chat, limit: _limit);
    }
    return _stream!;
  }

  List<Profile> _members(Chat chat) => [
    for (final id in chat.members) ?ref.read(profileProvider(id)).valueOrNull,
  ];

  /// Everyone's profile is needed to encrypt, so load any that are missing.
  Future<List<Profile>> _loadMembers(Chat chat) async {
    // A queued message still goes out after this screen has closed.
    final loaded = mounted ? _members(chat) : const <Profile>[];
    if (loaded.length == chat.members.length) return loaded;
    return (await Future.wait(chat.members.map(_users.get))).nonNulls.toList();
  }

  String _nameOf(String id) => id == ref.read(uidProvider)
      ? 'You'
      : ref.read(profileProvider(id)).valueOrNull?.displayName ?? 'Member';

  void _onTyping() {
    _typingStop?.cancel();
    _typingStop = Timer(const Duration(seconds: 3), _stopTyping);
    if (!_typing) {
      _typing = true;
      _repo.setTyping(widget.chatId, true).ignore();
    }
  }

  void _stopTyping() {
    if (!_typing) return;
    _typing = false;
    _repo.setTyping(widget.chatId, false).ignore();
  }

  MessageBody _body(
    String text, {
    MediaRef? media,
    List<String> poll = const [],
  }) => MessageBody(
    text: text,
    media: media,
    pollOptions: poll,
    replyPreview: _replyTo?.preview,
    replySender: _replyTo == null
        ? null
        : _replyTo!.isAI
        ? 'JARVIS'
        : ref
              .read(profileProvider(_replyTo!.senderId))
              .valueOrNull
              ?.displayName,
  );

  /// Starts a reply or an edit and puts the cursor in the message box.
  void _compose({Message? replyTo, Message? editing}) {
    setState(() {
      _replyTo = replyTo;
      _editing = editing;
      if (editing != null) _text.text = editing.body!.text;
    });
    // After the action sheet has closed and returned focus.
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _composerFocus.requestFocus();
    });
  }

  void _clearContext() => setState(() {
    _replyTo = null;
    _editing = null;
  });

  /// Sends finish in the order they were written, even when typed quickly.
  Future<void> _outbox = Future.value();

  Future<void> _sendText(Chat chat, String text) {
    final editing = _editing;
    final body = _body(text);
    final replyId = _replyTo?.id;
    _clearContext();
    _typingStop?.cancel();
    // Sending clears the typing mark itself; editing does not.
    editing != null ? _stopTyping() : _typing = false;
    final sent = _outbox.then((_) async {
      final current = await _repo.watchChat(chat.id).first ?? chat;
      final members = await _loadMembers(current);
      editing != null
          ? await _repo.edit(current, members, editing, text)
          : await _repo.send(current, members, body, replyTo: replyId);
      if (editing == null && _mention.hasMatch(text) && mounted) {
        unawaited(_askJarvis(chat, text.replaceAll(_mention, '').trim()));
      }
    });
    // A failure is reported to its own sender and must not stop the next one.
    _outbox = sent.catchError((_) {});
    return sent;
  }

  Future<void> _sendAttachment(
    Chat chat,
    Attachment file,
    String caption,
  ) async {
    final members = await _loadMembers(chat);
    final media = await ref
        .read(mediaRepoProvider)
        .uploadEncrypted(
          file.bytes,
          contentType: file.contentType,
          name: file.name,
          durationMs: file.durationMs,
        );
    final kind = file.durationMs != null
        ? MessageKind.voice
        : file.contentType.startsWith('image/')
        ? MessageKind.image
        : MessageKind.file;
    final body = _body(caption, media: media);
    final replyId = _replyTo?.id;
    _clearContext();
    await _repo.send(chat, members, body, kind: kind, replyTo: replyId);
  }

  Future<void> _createPoll(Chat chat) async {
    final poll = await showPollSheet(context);
    if (poll == null || !mounted) return;
    await guard(context, () async {
      await _repo.send(
        chat,
        await _loadMembers(chat),
        _body(poll.question, poll: poll.options),
        kind: MessageKind.poll,
      );
    });
  }

  // ─── JARVIS inside the chat ───────────────────────────────

  /// Sending chat text to a model leaves end-to-end encryption, so ask first.
  Future<AiClient?> _jarvisClient() async {
    final client = ref.read(aiSettingsProvider).client();
    if (client == null) {
      showMessage(context, 'Add an AI key in Jarvis settings first.');
      return null;
    }
    if (_jarvisAllowed) return client;
    _jarvisAllowed = await confirm(
      context,
      title: 'Share with JARVIS?',
      message:
          'Messages JARVIS reads are sent to ${client.provider.label} using your key. They leave end-to-end encryption.',
      action: 'Allow for this chat',
      danger: false,
    );
    return _jarvisAllowed ? client : null;
  }

  String _transcript(List<Message> newestFirst) => [
    for (final m in newestFirst.take(40).toList().reversed)
      if (!m.deleted && m.body != null)
        '${m.isAI ? 'JARVIS' : _nameOf(m.senderId)}: ${m.preview}',
  ].join('\n');

  Future<List<Message>> _recent(Chat chat) =>
      _repo.watchMessages(chat, limit: 40).first;

  Future<void> _askJarvis(Chat chat, String question) async {
    final client = await _jarvisClient();
    if (client == null || !mounted) return;
    setState(() => _jarvisBusy = true);
    await guard(context, () async {
      final answer = await client.complete(
        system: ref.read(aiSettingsProvider).systemPrompt,
        prompt:
            'Recent conversation:\n${_transcript(await _recent(chat))}\n\nAnswer this for the group: $question',
      );
      await _repo.send(
        chat,
        await _loadMembers(chat),
        MessageBody(text: answer),
        isAI: true,
      );
    });
    if (mounted) setState(() => _jarvisBusy = false);
  }

  /// Private help: the result is shown only to you.
  Future<void> _assist(
    Chat chat,
    String instruction, {
    bool insert = false,
  }) async {
    final client = await _jarvisClient();
    if (client == null || !mounted) return;
    setState(() => _jarvisBusy = true);
    await guard(context, () async {
      final result = await client.complete(
        system: ref.read(aiSettingsProvider).systemPrompt,
        prompt: '$instruction\n\n${_transcript(await _recent(chat))}',
      );
      if (!mounted) return;
      if (insert) {
        _text.text = result;
        return;
      }
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Space4.xl,
              0,
              Space4.xl,
              Space4.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: context.tokens.ai),
                    const SizedBox(width: Space4.s),
                    Text('JARVIS', style: context.type.titleLarge),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Copy',
                      icon: const Icon(Icons.copy_rounded),
                      onPressed: () => copyText(context, result),
                    ),
                  ],
                ),
                const SizedBox(height: Space4.s),
                SelectionArea(child: MarkdownBody(data: result)),
                const SizedBox(height: Space4.m),
                Text('Only you can see this.', style: context.type.bodySmall),
              ],
            ),
          ),
        ),
      );
    });
    if (mounted) setState(() => _jarvisBusy = false);
  }

  void _jarvisMenu(Chat chat) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        Widget item(IconData icon, String label, VoidCallback run) => ListTile(
          leading: Icon(icon, color: context.tokens.ai),
          title: Text(label),
          onTap: () {
            Navigator.pop(context);
            run();
          },
        );
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              item(
                Icons.bolt_rounded,
                'Catch me up',
                () => _assist(
                  chat,
                  'Summarise this chat in a few bullet points, then list anything I need to do.',
                ),
              ),
              item(
                Icons.quickreply_outlined,
                'Draft a reply',
                () => _assist(
                  chat,
                  'Write my next message ("You") in this chat. Reply with the message only.',
                  insert: true,
                ),
              ),
              item(
                Icons.translate_rounded,
                'Translate to English',
                () => _assist(
                  chat,
                  'Translate the last few messages to English, keeping the speaker names.',
                ),
              ),
              const ListTile(
                dense: true,
                title: Text(
                  'Mention @jarvis in a message to get an answer everyone can see.',
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─── Message actions ──────────────────────────────────────

  Future<void> _forward(Message message) async {
    final target = await showModalBottomSheet<Chat>(
      context: context,
      builder: (context) => SafeArea(
        child: Consumer(
          builder: (context, ref, _) {
            final chats =
                ref.watch(chatsProvider).valueOrNull ?? const <Chat>[];
            final uid = ref.watch(uidProvider);
            return ListView(
              shrinkWrap: true,
              children: [
                for (final c in chats)
                  WithProfile(
                    id: c.partnerOf(uid),
                    builder: (context, p) {
                      final name = c.isGroup ? c.name : p?.displayName ?? '…';
                      return ListTile(
                        leading: Avatar(
                          name: name,
                          group: c.isGroup,
                          mediaId: c.isGroup ? c.avatarId : p?.avatarId,
                        ),
                        title: Text(name),
                        onTap: () => Navigator.pop(context, c),
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
    if (target == null || !mounted) return;
    await guard(context, () async {
      final body = message.body!;
      await _repo.send(
        target,
        await _loadMembers(target),
        MessageBody(
          text: body.text,
          media: body.media,
          pollOptions: body.pollOptions,
        ),
        kind: message.kind,
        forwarded: true,
      );
      if (mounted) showMessage(context, 'Forwarded');
    });
  }

  void _actions(Chat chat, Message message) {
    final uid = ref.read(uidProvider);
    final mine = message.senderId == uid;
    final readable = !message.deleted && message.body != null;
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        Widget item(IconData icon, String label, VoidCallback run) => ListTile(
          leading: Icon(icon),
          title: Text(label),
          onTap: () {
            Navigator.pop(context);
            run();
          },
        );
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (readable)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (final emoji in reactionEmojis)
                        IconButton(
                          tooltip: 'React $emoji',
                          onPressed: () {
                            Navigator.pop(context);
                            guard(
                              this.context,
                              () => _repo.react(chat.id, message, emoji),
                            );
                          },
                          icon: Text(
                            emoji,
                            style: const TextStyle(fontSize: 26),
                          ),
                        ),
                    ],
                  ),
                if (readable) ...[
                  item(
                    Icons.reply_rounded,
                    'Reply',
                    () => _compose(replyTo: message),
                  ),
                  if (message.body!.text.isNotEmpty)
                    item(
                      Icons.copy_rounded,
                      'Copy',
                      () => copyText(this.context, message.body!.text),
                    ),
                  item(
                    Icons.forward_rounded,
                    'Forward',
                    () => _forward(message),
                  ),
                  item(
                    chat.pinned == message.id
                        ? Icons.push_pin
                        : Icons.push_pin_outlined,
                    chat.pinned == message.id ? 'Unpin' : 'Pin',
                    () => guard(
                      this.context,
                      () => _repo.pin(
                        chat.id,
                        chat.pinned == message.id ? null : message.id,
                      ),
                    ),
                  ),
                ],
                if (readable &&
                    mine &&
                    message.kind == MessageKind.text &&
                    !message.isAI)
                  item(
                    Icons.edit_outlined,
                    'Edit',
                    () => _compose(editing: message),
                  ),
                if (!message.deleted &&
                    (mine || !chat.isGroup || chat.admins.contains(uid)))
                  item(
                    Icons.delete_outline_rounded,
                    'Delete for everyone',
                    () => guard(
                      this.context,
                      () => _repo.deleteForEveryone(chat, message),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Layout ───────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(chatProvider(widget.chatId));
    return Scaffold(
      body: AsyncView(
        value: chat,
        builder: (chat) {
          if (chat == null) {
            return EmptyState(
              icon: Icons.forum_outlined,
              title: 'Chat unavailable',
              message: 'It was deleted, or you are no longer a member.',
              actionLabel: 'Back to chats',
              onAction: () => context.go('/chats'),
            );
          }
          return _conversation(chat);
        },
      ),
    );
  }

  Widget _conversation(Chat chat) {
    final t = context.tokens;
    final uid = ref.watch(uidProvider);
    // Watching keeps names fresh and public keys ready for sending.
    final profiles = {
      for (final id in chat.members)
        id: ref.watch(profileProvider(id)).valueOrNull,
    };
    final partner = chat.isGroup ? null : profiles[chat.partnerOf(uid)];
    final blocked =
        ref.watch(blockedProvider).valueOrNull?.contains(chat.partnerOf(uid)) ??
        false;
    final title = chat.isGroup ? chat.name : partner?.displayName ?? '…';
    final typing = [
      for (final e in chat.typing.entries)
        if (e.key != uid &&
            DateTime.now().difference(e.value) < const Duration(seconds: 8))
          profiles[e.key]?.displayName ?? 'Someone',
    ];
    final subtitle = typing.isNotEmpty
        ? '${chat.isGroup ? '${typing.first} is ' : ''}typing…'
        : chat.isGroup
        ? '${chat.members.length} ${chat.members.length == 1 ? 'member' : 'members'} · encrypted'
        : partner?.isOnline ?? false
        ? 'Online · encrypted'
        : 'End-to-end encrypted';

    return Column(
      children: [
        Glass(
          child: AppBar(
            automaticallyImplyLeading: false,
            leading: widget.embedded
                ? null
                : BackButton(
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/chats'),
                  ),
            titleSpacing: widget.embedded ? Space4.l : 0,
            title: InkWell(
              onTap: () => context.push('/chat-info/${chat.id}'),
              child: Row(
                children: [
                  Avatar(
                    name: title,
                    group: chat.isGroup,
                    mediaId: chat.isGroup ? chat.avatarId : partner?.avatarId,
                    size: 38,
                    online: partner?.isOnline ?? false,
                  ),
                  const SizedBox(width: Space4.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: context.type.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          subtitle,
                          style: context.type.bodySmall?.copyWith(
                            color: typing.isNotEmpty ? t.success : null,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Ask JARVIS',
                onPressed: () => _jarvisMenu(chat),
                icon: Icon(Icons.auto_awesome, color: t.ai),
              ),
              IconButton(
                tooltip: 'Chat details',
                onPressed: () => context.push('/chat-info/${chat.id}'),
                icon: const Icon(Icons.more_vert_rounded),
              ),
            ],
          ),
        ),
        if (_jarvisBusy) LinearProgressIndicator(minHeight: 2, color: t.ai),
        Expanded(
          child: StreamBuilder<List<Message>>(
            stream: _messages(chat),
            builder: (context, snap) {
              if (snap.hasError) {
                return EmptyState(
                  icon: Icons.cloud_off_rounded,
                  title: 'Could not load messages',
                  message: friendlyError(snap.error!),
                );
              }
              final messages = snap.data;
              if (messages == null) {
                return const Center(child: CircularProgressIndicator());
              }
              _hasOlder = messages.length >= _limit;
              _markRead(chat, messages, uid);
              if (messages.isEmpty) {
                return const EmptyState(
                  icon: Icons.lock_outline_rounded,
                  title: 'Say hello',
                  message: 'Messages here are end-to-end encrypted.',
                );
              }
              final pinned = messages
                  .where((m) => m.id == chat.pinned && !m.deleted)
                  .firstOrNull;
              return Column(
                children: [
                  if (pinned != null)
                    Material(
                      color: t.surfaceHigh,
                      child: ListTile(
                        dense: true,
                        leading: const Icon(Icons.push_pin_rounded, size: 18),
                        title: Text(
                          pinned.preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          tooltip: 'Unpin',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () =>
                              guard(context, () => _repo.pin(chat.id, null)),
                        ),
                      ),
                    ),
                  Expanded(
                    // Reversed, so the chat opens on the newest message.
                    child: ListView.builder(
                      controller: _scroll,
                      reverse: true,
                      padding: const EdgeInsets.symmetric(vertical: Space4.m),
                      itemCount: messages.length,
                      // Keeps each bubble's state (a press, a playing voice
                      // note) when a new message shifts the list.
                      findChildIndexCallback: (key) {
                        final i = messages.indexWhere(
                          (m) => ValueKey(m.id) == key,
                        );
                        return i < 0 ? null : i;
                      },
                      itemBuilder: (context, i) {
                        final m = messages[i];
                        final older = i + 1 < messages.length
                            ? messages[i + 1]
                            : null;
                        final newDay =
                            older == null ||
                            dayLabel(older.createdAt) != dayLabel(m.createdAt);
                        final mine = m.senderId == uid && !m.isAI;
                        final readers = chat.reads.entries
                            .where(
                              (e) =>
                                  e.key != uid &&
                                  !e.value.isBefore(m.createdAt),
                            )
                            .length;
                        return Column(
                          key: ValueKey(m.id),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (newDay)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: Space4.m,
                                ),
                                child: Text(
                                  dayLabel(m.createdAt),
                                  textAlign: TextAlign.center,
                                  style: context.type.bodySmall,
                                ),
                              ),
                            MessageBubble(
                              message: m,
                              mine: mine,
                              myId: uid,
                              memberCount: chat.members.length,
                              senderName:
                                  chat.isGroup &&
                                      !mine &&
                                      (older == null ||
                                          older.senderId != m.senderId)
                                  ? profiles[m.senderId]?.displayName
                                  : null,
                              read: readers >= chat.members.length - 1,
                              onLongPress: () => _actions(chat, m),
                              onReply: () {
                                if (!m.deleted && m.body != null) {
                                  _compose(replyTo: m);
                                }
                              },
                              onVote: (option) => guard(
                                context,
                                () => _repo.vote(chat.id, m.id, option),
                              ),
                              onReact: (emoji) => guard(
                                context,
                                () => _repo.react(chat.id, m, emoji),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (blocked)
          const SafeArea(
            child: Padding(
              padding: EdgeInsets.all(Space4.l),
              child: Text(
                'You blocked this person. Unblock them in Settings to reply.',
              ),
            ),
          )
        else
          Composer(
            controller: _text,
            focusNode: _composerFocus,
            onSendText: (text) => _sendText(chat, text),
            onSendAttachment: (file, caption) =>
                _sendAttachment(chat, file, caption),
            onCreatePoll: () => _createPoll(chat),
            onTyping: _onTyping,
            banner: _replyTo == null && _editing == null
                ? null
                : ListTile(
                    dense: true,
                    leading: Icon(
                      _editing != null
                          ? Icons.edit_outlined
                          : Icons.reply_rounded,
                    ),
                    title: Text(
                      _editing != null
                          ? 'Editing message'
                          : 'Replying to ${_nameOf(_replyTo!.senderId)}',
                    ),
                    subtitle: Text(
                      (_editing ?? _replyTo)!.preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      tooltip: 'Cancel',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        if (_editing != null) _text.clear();
                        _clearContext();
                      },
                    ),
                  ),
          ),
      ],
    );
  }

  void _markRead(Chat chat, List<Message> messages, String uid) {
    final latest = messages
        .where((m) => m.senderId != uid && !m.pending)
        .firstOrNull;
    if (latest == null) return;
    final read = chat.reads[uid];
    if (read != null && !read.isBefore(latest.createdAt)) return;
    if (_markedUpTo == latest.createdAt) return;
    _markedUpTo = latest.createdAt;
    _repo.markRead(chat.id).ignore();
  }
}
