import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../ai/assistant.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/providers.dart';
import '../chat/composer.dart';

const storyGradients = [
  [Color(0xFF1D63E8), Color(0xFFC9157A)],
  [Color(0xFF006A78), Color(0xFF6236C9)],
  [Color(0xFF8A2D00), Color(0xFFB7106D)],
  [Color(0xFF0B6B45), Color(0xFF1558C9)],
];

/// Creates a post, or a 24-hour story when [story] is true.
Future<void> showCreateSheet(BuildContext context, {bool story = false}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => _CreateSheet(story: story),
    );

class _CreateSheet extends ConsumerStatefulWidget {
  const _CreateSheet({required this.story});
  final bool story;

  @override
  ConsumerState<_CreateSheet> createState() => _CreateSheetState();
}

class _CreateSheetState extends ConsumerState<_CreateSheet> {
  final _text = TextEditingController();
  Attachment? _photo;
  late bool _story = widget.story;
  bool _followersOnly = false;
  bool _busy = false;
  int _style = 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _writeCaption() async {
    final client = ref.read(aiSettingsProvider).client();
    if (client == null) {
      showMessage(context, 'Add an AI key in Jarvis settings first.');
      return;
    }
    setState(() => _busy = true);
    await guard(context, () async {
      _text.text = await client.complete(
        system:
            'Write one short social media caption. Reply with the caption only.',
        prompt: _text.text.trim().isEmpty
            ? 'A caption for a photo I am sharing.'
            : 'Improve this: ${_text.text}',
      );
    });
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _publish(bool private) async {
    if (_text.text.trim().isEmpty && _photo == null) return;
    setState(() => _busy = true);
    final ok = await guard(context, () async {
      final posts = ref.read(postRepoProvider);
      final mediaId = _photo == null
          ? null
          : await ref
                .read(mediaRepoProvider)
                .uploadPublic(_photo!.bytes, _photo!.contentType);
      final followers = private || _followersOnly;
      if (_story) {
        await posts.addStory(
          text: _text.text,
          followersOnly: followers,
          mediaId: mediaId,
          style: _style,
        );
      } else {
        await posts.create(
          text: _text.text,
          followersOnly: followers,
          mediaId: mediaId,
        );
      }
      ref.invalidate(_story ? storiesProvider : feedProvider);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final private = ref.watch(meProvider)?.isPrivate ?? false;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Space4.l, 0, Space4.l, Space4.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Post')),
                  ButtonSegment(value: true, label: Text('Story · 24h')),
                ],
                selected: {_story},
                onSelectionChanged: (s) => setState(() => _story = s.first),
              ),
              const SizedBox(height: Space4.m),
              TextField(
                controller: _text,
                autofocus: true,
                minLines: 3,
                maxLines: 8,
                maxLength: _story ? 300 : 2000,
                decoration: InputDecoration(
                  hintText: _story ? 'Share a moment' : 'What is happening?',
                ),
              ),
              if (_photo != null)
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(Radii.m),
                      child: Image.memory(
                        _photo!.bytes,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Remove photo',
                      onPressed: () => setState(() => _photo = null),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                )
              else if (_story)
                Row(
                  children: [
                    for (var i = 0; i < storyGradients.length; i++)
                      Semantics(
                        label: 'Background ${i + 1}',
                        selected: _style == i,
                        button: true,
                        child: GestureDetector(
                          onTap: () => setState(() => _style = i),
                          child: Container(
                            margin: const EdgeInsets.only(right: Space4.s),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: storyGradients[i],
                              ),
                              border: _style == i
                                  ? Border.all(
                                      color: context.tokens.text,
                                      width: 3,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              Row(
                children: [
                  IconButton(
                    tooltip: 'Add photo',
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    onPressed: () => guard(context, () async {
                      final photo = await pickPhoto(ImageSource.gallery);
                      if (photo != null) setState(() => _photo = photo);
                    }),
                  ),
                  IconButton(
                    tooltip: 'Write with JARVIS',
                    icon: Icon(Icons.auto_awesome, color: context.tokens.ai),
                    onPressed: _busy ? null : _writeCaption,
                  ),
                  const Spacer(),
                  FilterChip(
                    label: const Text('Followers only'),
                    selected: private || _followersOnly,
                    onSelected: private
                        ? null
                        : (v) => setState(() => _followersOnly = v),
                  ),
                ],
              ),
              const SizedBox(height: Space4.m),
              FilledButton(
                onPressed: _busy ? null : () => _publish(private),
                child: Text(_busy ? 'Working…' : 'Share'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
