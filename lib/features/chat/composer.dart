import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../ai/assistant.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';

@immutable
class Attachment {
  const Attachment(this.bytes, this.contentType, this.name, {this.durationMs});
  final Uint8List bytes;
  final String contentType;
  final String name;
  final int? durationMs;
}

/// Picks a photo and shrinks it enough to fit the free-tier size limit.
Future<Attachment?> pickPhoto(ImageSource source) async {
  final file = await ImagePicker().pickImage(
    source: source,
    maxWidth: 1440,
    maxHeight: 1440,
    imageQuality: 72,
  );
  if (file == null) return null;
  return Attachment(
    await file.readAsBytes(),
    file.mimeType ?? 'image/jpeg',
    file.name,
  );
}

/// The message box: text, attachments, polls, voice notes and Ghostwriter.
class Composer extends ConsumerStatefulWidget {
  const Composer({
    super.key,
    required this.controller,
    required this.onSendText,
    required this.onSendAttachment,
    required this.onCreatePoll,
    this.onTyping,
    this.banner,
    this.focusNode,
  });

  final TextEditingController controller;
  final Future<void> Function(String text) onSendText;
  final Future<void> Function(Attachment file, String caption) onSendAttachment;
  final VoidCallback onCreatePoll;
  final VoidCallback? onTyping;
  final FocusNode? focusNode;

  /// Reply or edit context shown above the field.
  final Widget? banner;

  @override
  ConsumerState<Composer> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<Composer> {
  AudioRecorder? _recorder;
  Timer? _ticker;
  DateTime? _recordingSince;
  bool _sending = false;
  bool _rewriting = false;

  TextEditingController get _text => widget.controller;

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
  }

  @override
  void dispose() {
    _text.removeListener(_changed);
    _ticker?.cancel();
    _recorder?.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _sending) return;
    _text.clear();
    setState(() => _sending = true);
    final ok = await guard(context, () => widget.onSendText(text));
    if (!ok && mounted && _text.text.isEmpty) _text.text = text;
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _attach(Future<Attachment?> Function() pick) async {
    await guard(context, () async {
      final file = await pick();
      if (file == null) return;
      setState(() => _sending = true);
      final caption = _text.text.trim();
      await widget.onSendAttachment(file, caption);
      _text.clear();
    });
    if (mounted) setState(() => _sending = false);
  }

  Future<Attachment?> _pickFile() async {
    final result = await FilePicker.pickFiles(withData: true);
    final file = result?.files.single;
    if (file?.bytes == null) return null;
    return Attachment(file!.bytes!, 'application/octet-stream', file.name);
  }

  void _showAttachMenu() {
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              item(
                Icons.photo_library_outlined,
                'Photo',
                () => _attach(() => pickPhoto(ImageSource.gallery)),
              ),
              if (!kIsWeb)
                item(
                  Icons.photo_camera_outlined,
                  'Camera',
                  () => _attach(() => pickPhoto(ImageSource.camera)),
                ),
              item(Icons.attach_file_rounded, 'File', () => _attach(_pickFile)),
              item(Icons.poll_outlined, 'Poll', widget.onCreatePoll),
              const SizedBox(height: Space4.s),
            ],
          ),
        );
      },
    );
  }

  // ─── Voice notes ──────────────────────────────────────────

  Future<void> _startRecording() async {
    await guard(context, () async {
      final recorder = _recorder ??= AudioRecorder();
      if (!await recorder.hasPermission()) {
        throw Exception('Allow microphone access to record voice messages.');
      }
      const config = RecordConfig(
        encoder: AudioEncoder.opus,
        bitRate: 24000,
        numChannels: 1,
      );
      final path = kIsWeb
          ? ''
          : '${(await getTemporaryDirectory()).path}/voice.ogg';
      await recorder.start(config, path: path);
      _recordingSince = DateTime.now();
      // 2 minutes at 24 kbps is well inside the upload limit.
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {});
        if (_elapsed >= const Duration(minutes: 2)) _stopRecording(send: true);
      });
      setState(() {});
    });
  }

  Duration get _elapsed => _recordingSince == null
      ? Duration.zero
      : DateTime.now().difference(_recordingSince!);

  Future<void> _stopRecording({required bool send}) async {
    final duration = _elapsed;
    _ticker?.cancel();
    setState(() => _recordingSince = null);
    final path = await _recorder?.stop();
    if (!send || path == null || duration < const Duration(seconds: 1)) return;
    await _attach(() async {
      // On web the path is a blob: URL; elsewhere it is a file.
      final bytes = kIsWeb
          ? await http.readBytes(Uri.parse(path))
          : await XFile(path).readAsBytes();
      return Attachment(
        bytes,
        kIsWeb ? 'audio/webm' : 'audio/ogg',
        'voice',
        durationMs: duration.inMilliseconds,
      );
    });
  }

  // ─── Ghostwriter ──────────────────────────────────────────

  Future<void> _ghostwrite() async {
    final client = ref.read(aiSettingsProvider).client();
    if (client == null) {
      showMessage(
        context,
        'Add an AI key in Jarvis settings to use Ghostwriter.',
      );
      return;
    }
    final original = _text.text.trim();
    const tones = {
      'Professional': 'concise and professional',
      'Friendly': 'warm and friendly',
      'Shorter': 'as short as possible without losing meaning',
      'Fix grammar': 'the same, with spelling and grammar corrected',
    };
    final tone = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final name in tones.keys)
              ListTile(
                title: Text(name),
                onTap: () => Navigator.pop(context, name),
              ),
          ],
        ),
      ),
    );
    if (tone == null || !mounted) return;
    setState(() => _rewriting = true);
    await guard(context, () async {
      final result = await client.complete(
        system:
            'Rewrite the message so it is ${tones[tone]}. Keep its language. Reply with the rewritten message only.',
        prompt: original,
      );
      if (!mounted) return;
      final use = await confirm(
        context,
        title: 'Ghostwriter suggestion',
        message: result,
        action: 'Use this',
      );
      if (use) _text.text = result;
    });
    if (mounted) setState(() => _rewriting = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final recording = _recordingSince != null;
    final hasText = _text.text.trim().isNotEmpty;

    return Glass(
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_sending || _rewriting)
              const LinearProgressIndicator(minHeight: 2),
            ?widget.banner,
            Padding(
              padding: const EdgeInsets.all(Space4.s),
              child: recording
                  ? Row(
                      children: [
                        IconButton(
                          tooltip: 'Discard recording',
                          onPressed: () => _stopRecording(send: false),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: t.danger,
                          ),
                        ),
                        Icon(
                          Icons.fiber_manual_record_rounded,
                          color: t.danger,
                          size: 14,
                        ),
                        const SizedBox(width: Space4.s),
                        Text(
                          'Recording ${_elapsed.inMinutes}:${(_elapsed.inSeconds % 60).toString().padLeft(2, '0')}',
                        ),
                        const Spacer(),
                        IconButton.filled(
                          tooltip: 'Send voice message',
                          onPressed: () => _stopRecording(send: true),
                          icon: const Icon(Icons.send_rounded),
                        ),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        IconButton(
                          tooltip: 'Attach',
                          onPressed: _sending ? null : _showAttachMenu,
                          icon: const Icon(Icons.add_rounded),
                        ),
                        Expanded(
                          child: CallbackShortcuts(
                            bindings: {
                              // Enter sends on desktop and web; Shift+Enter adds a line.
                              const SingleActivator(LogicalKeyboardKey.enter):
                                  _send,
                            },
                            child: TextField(
                              controller: _text,
                              focusNode: widget.focusNode,
                              minLines: 1,
                              maxLines: 5,
                              textCapitalization: TextCapitalization.sentences,
                              onChanged: (_) => widget.onTyping?.call(),
                              decoration: const InputDecoration(
                                hintText: 'Message',
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (hasText)
                          IconButton(
                            tooltip: 'Ghostwriter',
                            onPressed: _rewriting ? null : _ghostwrite,
                            icon: Icon(
                              Icons.auto_fix_high_rounded,
                              color: t.ai,
                            ),
                          ),
                        const SizedBox(width: Space4.xs),
                        hasText
                            ? IconButton.filled(
                                tooltip: 'Send',
                                onPressed: _sending ? null : _send,
                                icon: const Icon(Icons.send_rounded),
                              )
                            : IconButton(
                                tooltip: 'Record voice message',
                                onPressed: _sending ? null : _startRecording,
                                icon: const Icon(Icons.mic_none_rounded),
                              ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
