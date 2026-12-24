import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

/// One message. Solid fills (no blur) keep long conversations smooth.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.mine,
    required this.myId,
    required this.memberCount,
    required this.onLongPress,
    required this.onReply,
    required this.onVote,
    required this.onReact,
    this.senderName,
    this.read = false,
  });

  final Message message;
  final bool mine;
  final String myId;
  final int memberCount;
  final String? senderName;
  final bool read;
  final VoidCallback onLongPress;
  final VoidCallback onReply;
  final ValueChanged<int> onVote;
  final ValueChanged<String> onReact;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ai = message.isAI;
    // White text only ever sits on the dark brand gradient.
    final onGradient = mine && !ai;
    final textColor = onGradient ? Colors.white : t.text;
    final softColor = onGradient
        ? Colors.white.withValues(alpha: 0.82)
        : t.textFaint;
    final body = message.body;

    final bubble = Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      decoration: BoxDecoration(
        gradient: onGradient ? Tokens.brandGradient : null,
        color: onGradient ? null : t.surface,
        border: Border.all(
          color: ai
              ? t.ai.withValues(alpha: 0.6)
              : (onGradient ? Colors.transparent : t.outline),
        ),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(mine ? 18 : 4),
          bottomRight: Radius.circular(mine ? 4 : 18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ai)
            Text(
              'JARVIS',
              style: context.type.bodySmall?.copyWith(
                color: t.ai,
                fontWeight: FontWeight.w800,
              ),
            )
          else if (senderName != null)
            Text(
              senderName!,
              style: context.type.bodySmall?.copyWith(
                color: t.pink,
                fontWeight: FontWeight.w700,
              ),
            ),
          if (message.forwarded)
            Text(
              'Forwarded',
              style: context.type.bodySmall?.copyWith(
                color: softColor,
                fontStyle: FontStyle.italic,
              ),
            ),
          if (body?.replyPreview != null && !message.deleted)
            Container(
              margin: const EdgeInsets.only(bottom: Space4.xs),
              padding: const EdgeInsets.only(left: Space4.s),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: onGradient ? Colors.white : t.pink,
                    width: 3,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    body!.replySender ?? '',
                    style: context.type.bodySmall?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    body.replyPreview!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.bodySmall?.copyWith(color: softColor),
                  ),
                ],
              ),
            ),
          if (message.deleted || body == null)
            Text(
              message.deleted
                  ? 'Message deleted'
                  : 'This message cannot be read on this device',
              style: context.type.bodyMedium?.copyWith(
                color: softColor,
                fontStyle: FontStyle.italic,
              ),
            )
          else
            ..._content(context, body, textColor, softColor),
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message.expiresAt != null) ...[
                Icon(Icons.timer_outlined, size: 12, color: softColor),
                const SizedBox(width: 3),
              ],
              Text(
                '${message.edited && !message.deleted ? 'edited · ' : ''}${clockTime(message.createdAt)}',
                style: context.type.bodySmall?.copyWith(
                  fontSize: 11,
                  color: softColor,
                ),
              ),
              if (mine) ...[
                const SizedBox(width: 4),
                Icon(
                  message.pending
                      ? Icons.schedule_rounded
                      : read
                      ? Icons.done_all_rounded
                      : Icons.done_rounded,
                  size: 14,
                  color: read ? Tokens.quantumCyan : softColor,
                  semanticLabel: message.pending
                      ? 'Sending'
                      : read
                      ? 'Read'
                      : 'Sent',
                ),
              ],
            ],
          ),
        ],
      ),
    );

    final counts = <String, int>{};
    for (final emoji in message.reactions.values) {
      counts[emoji] = (counts[emoji] ?? 0) + 1;
    }

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: (MediaQuery.sizeOf(context).width * 0.8).clamp(0, 520),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space4.m,
            vertical: 3,
          ),
          child: Column(
            crossAxisAlignment: mine
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onLongPress: onLongPress,
                onSecondaryTap: onLongPress,
                onHorizontalDragEnd: (d) {
                  if ((d.primaryVelocity ?? 0) > 250) onReply();
                },
                child: bubble,
              ),
              if (counts.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Wrap(
                    spacing: 4,
                    children: [
                      for (final e in counts.entries)
                        ActionChip(
                          visualDensity: VisualDensity.compact,
                          label: Text('${e.key} ${e.value}'),
                          side: message.reactions[myId] == e.key
                              ? BorderSide(color: t.blue, width: 1.5)
                              : null,
                          onPressed: () => onReact(e.key),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    MessageBody body,
    Color color,
    Color soft,
  ) {
    final style = context.type.bodyLarge!.copyWith(color: color);
    final media = body.media;
    final caption = body.text.isEmpty
        ? null
        : message.isAI
        ? SelectionArea(child: MarkdownBody(data: body.text))
        : Text(body.text, style: style);

    return switch (message.kind) {
      MessageKind.text => [?caption],
      MessageKind.image when media != null => [
        ClipRRect(
          borderRadius: BorderRadius.circular(Radii.s),
          child: GestureDetector(
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => Dialog.fullscreen(
                backgroundColor: Colors.black,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: InteractiveViewer(
                        child: MediaImage(media: media, fit: BoxFit.contain),
                      ),
                    ),
                    SafeArea(
                      child: CloseButton(
                        color: Colors.white,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            child: MediaImage(media: media, width: 260),
          ),
        ),
        ?caption,
      ],
      MessageKind.voice when media != null => [
        VoicePlayer(media: media, color: color),
      ],
      MessageKind.file when media != null => [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insert_drive_file_outlined, color: color),
            const SizedBox(width: Space4.s),
            Flexible(
              child: Text(
                media.name,
                style: style,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: Space4.s),
            Text(
              '${(media.size / 1000).ceil()} KB',
              style: context.type.bodySmall?.copyWith(color: soft),
            ),
          ],
        ),
        ?caption,
      ],
      MessageKind.poll => [
        Text(body.text, style: style.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: Space4.s),
        for (var i = 0; i < body.pollOptions.length; i++)
          _PollOption(
            label: body.pollOptions[i],
            count: message.votes.values.where((v) => v == i).length,
            total: message.votes.length,
            chosen: message.votes[myId] == i,
            color: color,
            accent: color == Colors.white ? color : context.tokens.blue,
            onTap: () => onVote(i),
          ),
      ],
      _ => [?caption],
    };
  }
}

class _PollOption extends StatelessWidget {
  const _PollOption({
    required this.label,
    required this.count,
    required this.total,
    required this.chosen,
    required this.color,
    required this.accent,
    required this.onTap,
  });
  final String label;
  final int count;
  final int total;
  final bool chosen;
  final Color color;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: chosen,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: SizedBox(
          width: 240,
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    chosen ? Icons.check_circle_rounded : Icons.circle_outlined,
                    size: 18,
                    color: chosen ? accent : color,
                  ),
                  const SizedBox(width: Space4.s),
                  Expanded(
                    child: Text(label, style: TextStyle(color: color)),
                  ),
                  Text('$count', style: TextStyle(color: color)),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: total == 0 ? 0 : count / total,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
                color: accent,
                backgroundColor: color.withValues(alpha: 0.16),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class VoicePlayer extends ConsumerStatefulWidget {
  const VoicePlayer({super.key, required this.media, required this.color});
  final MediaRef media;
  final Color color;

  @override
  ConsumerState<VoicePlayer> createState() => _VoicePlayerState();
}

class _VoicePlayerState extends ConsumerState<VoicePlayer> {
  AudioPlayer? _player;
  bool _playing = false;
  double _progress = 0;

  int get _duration => widget.media.durationMs ?? 0;

  Future<void> _toggle() async {
    var player = _player;
    if (_playing) {
      await player?.pause();
      setState(() => _playing = false);
      return;
    }
    await guard(context, () async {
      if (player == null) {
        final bytes = await ref.read(mediaRepoProvider).loadRef(widget.media);
        player = _player = AudioPlayer();
        player!.onPositionChanged.listen((p) {
          if (mounted && _duration > 0) {
            setState(
              () => _progress = (p.inMilliseconds / _duration).clamp(0, 1),
            );
          }
        });
        player!.onPlayerComplete.listen((_) {
          if (mounted) {
            setState(() {
              _playing = false;
              _progress = 0;
            });
          }
        });
        await player!.play(
          BytesSource(bytes, mimeType: widget.media.contentType),
        );
      } else if (_progress == 0) {
        await player!.play(
          BytesSource(
            await ref.read(mediaRepoProvider).loadRef(widget.media),
            mimeType: widget.media.contentType,
          ),
        );
      } else {
        await player!.resume();
      }
      if (mounted) setState(() => _playing = true);
    });
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seconds = _duration ~/ 1000;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: _playing ? 'Pause' : 'Play voice message',
          onPressed: _toggle,
          icon: Icon(
            _playing
                ? Icons.pause_circle_filled_rounded
                : Icons.play_circle_fill_rounded,
            color: widget.color,
            size: 36,
          ),
        ),
        SizedBox(
          width: 140,
          child: CustomPaint(
            size: const Size(140, 28),
            painter: _Wave(widget.media.id.hashCode, _progress, widget.color),
          ),
        ),
        const SizedBox(width: Space4.s),
        Text(
          '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
          style: TextStyle(color: widget.color),
        ),
      ],
    );
  }
}

/// Pulse Wave: a bar pattern unique to each recording that fills as it plays.
class _Wave extends CustomPainter {
  _Wave(this.seed, this.progress, this.color);
  final int seed;
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const bars = 30;
    var state = seed & 0x7fffffff;
    final step = size.width / bars;
    for (var i = 0; i < bars; i++) {
      state = (state * 1103515245 + 12345) & 0x7fffffff;
      final height = 6 + (state % 1000) / 1000 * (size.height - 6);
      final paint = Paint()
        ..color = color.withValues(alpha: i / bars < progress ? 1 : 0.4)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = step * 0.55;
      final x = i * step + step / 2;
      canvas.drawLine(
        Offset(x, (size.height - height) / 2),
        Offset(x, (size.height + height) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Wave old) =>
      old.progress != progress || old.color != color;
}
