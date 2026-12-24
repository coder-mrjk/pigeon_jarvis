import 'package:flutter/material.dart';

import '../../core/theme.dart';

typedef PollDraft = ({String question, List<String> options});

/// The question and distinct options, or null when it is not a poll yet.
PollDraft? pollFrom(String question, Iterable<String> options) {
  final q = question.trim();
  final seen = <String>{};
  final kept = [
    for (final o in options)
      if (o.trim().isNotEmpty && seen.add(o.trim().toLowerCase())) o.trim(),
  ];
  return q.isEmpty || kept.length < 2 ? null : (question: q, options: kept);
}

Future<PollDraft?> showPollSheet(BuildContext context) =>
    showModalBottomSheet<PollDraft>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _PollSheet(),
    );

class _PollSheet extends StatefulWidget {
  const _PollSheet();

  @override
  State<_PollSheet> createState() => _PollSheetState();
}

class _PollSheetState extends State<_PollSheet> {
  static const _maxOptions = 6;
  final _question = TextEditingController();
  final _options = [TextEditingController(), TextEditingController()];

  @override
  void dispose() {
    _question.dispose();
    for (final c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = pollFrom(_question.text, _options.map((c) => c.text));
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Space4.l, 0, Space4.l, Space4.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('New poll', style: context.type.titleLarge),
              const SizedBox(height: Space4.l),
              TextField(
                controller: _question,
                autofocus: true,
                maxLength: 200,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Question',
                  counterText: '',
                ),
                onChanged: (_) => setState(() {}),
              ),
              for (var i = 0; i < _options.length; i++) ...[
                const SizedBox(height: Space4.m),
                TextField(
                  controller: _options[i],
                  maxLength: 80,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Option ${i + 1}',
                    counterText: '',
                    suffixIcon: _options.length > 2
                        ? IconButton(
                            tooltip: 'Remove option ${i + 1}',
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () =>
                                setState(() => _options.removeAt(i).dispose()),
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
              if (_options.length < _maxOptions)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () =>
                        setState(() => _options.add(TextEditingController())),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add option'),
                  ),
                ),
              const SizedBox(height: Space4.m),
              FilledButton(
                onPressed: draft == null
                    ? null
                    : () => Navigator.pop(context, draft),
                child: const Text('Send poll'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
