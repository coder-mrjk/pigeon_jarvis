import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../ai/ai_client.dart';
import '../../ai/assistant.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';

class JarvisSettingsScreen extends ConsumerStatefulWidget {
  const JarvisSettingsScreen({super.key});

  @override
  ConsumerState<JarvisSettingsScreen> createState() =>
      _JarvisSettingsScreenState();
}

class _JarvisSettingsScreenState extends ConsumerState<JarvisSettingsScreen> {
  bool _testing = false;

  Future<void> _test() async {
    final client = ref.read(aiSettingsProvider).client();
    if (client == null) return;
    setState(() => _testing = true);
    await guard(context, () async {
      await client.complete(
        system: 'Reply with one word.',
        prompt: 'Say ready.',
      );
      if (mounted) {
        showMessage(context, 'Connected to ${client.provider.label}');
      }
    });
    if (mounted) setState(() => _testing = false);
  }

  Future<void> _pickModel() async {
    final settings = ref.read(aiSettingsProvider);
    final client = settings.client();
    if (client == null) return;
    await guard(context, () async {
      final models = await client.listModels();
      if (!mounted) return;
      final chosen = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        builder: (context) =>
            _ModelPicker(models: models, current: settings.model),
      );
      if (chosen != null) {
        await ref
            .read(aiSettingsProvider.notifier)
            .setModel(client.provider, chosen);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(aiSettingsProvider);
    final controller = ref.read(aiSettingsProvider.notifier);
    final provider = settings.provider;
    final key = settings.keys[provider] ?? '';

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: Space4.xl, bottom: Space4.s),
      child: Text(text, style: context.type.titleMedium),
    );

    return Scaffold(
      appBar: AppBar(
        leading: const BackOrHome(),
        title: const Text('Jarvis settings'),
      ),
      body: Centered(
        child: ListView(
          padding: const EdgeInsets.all(Space4.l),
          children: [
            heading('Provider'),
            Wrap(
              spacing: Space4.s,
              runSpacing: Space4.s,
              children: [
                for (final p in AiProvider.values)
                  ChoiceChip(
                    label: Text(p.label),
                    selected: p == provider,
                    onSelected: (_) => controller.setProvider(p),
                  ),
              ],
            ),
            heading('API key'),
            Card2(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    key.isEmpty
                        ? 'No key saved.'
                        : 'Saved on this device: ••••${key.length > 4 ? key.substring(key.length - 4) : ''}',
                  ),
                  const SizedBox(height: Space4.m),
                  Wrap(
                    spacing: Space4.s,
                    runSpacing: Space4.s,
                    children: [
                      FilledButton(
                        onPressed: () async {
                          final value = await askText(
                            context,
                            title: '${provider.label} key',
                            hint: 'Paste your key',
                            maxLength: 300,
                          );
                          if (value != null && value.isNotEmpty) {
                            await controller.setKey(provider, value);
                          }
                        },
                        child: Text(key.isEmpty ? 'Add key' : 'Replace key'),
                      ),
                      OutlinedButton(
                        onPressed: () => launchUrl(
                          Uri.parse(provider.keyUrl),
                          mode: LaunchMode.externalApplication,
                        ),
                        child: const Text('Get a key'),
                      ),
                      if (key.isNotEmpty) ...[
                        OutlinedButton(
                          onPressed: _testing ? null : _test,
                          child: Text(_testing ? 'Testing…' : 'Test'),
                        ),
                        TextButton(
                          onPressed: () => controller.setKey(provider, ''),
                          child: const Text('Remove'),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: Space4.s),
                  Text(
                    'Your key is never uploaded to PIGEON. Add it again on each device.',
                    style: context.type.bodySmall,
                  ),
                ],
              ),
            ),
            heading('Model'),
            Card2(
              onTap: key.isEmpty ? null : _pickModel,
              child: Row(
                children: [
                  Expanded(child: Text(settings.model)),
                  Text(
                    key.isEmpty ? 'Add a key to change' : 'Change',
                    style: context.type.bodySmall,
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            heading('Personality'),
            Wrap(
              spacing: Space4.s,
              runSpacing: Space4.s,
              children: [
                for (final p in AiPersona.values)
                  ChoiceChip(
                    label: Text(p.label),
                    selected: p == settings.persona,
                    onSelected: (_) => controller.setPersona(p),
                  ),
              ],
            ),
            heading('Memory'),
            Card2(
              onTap: () async {
                final value = await askText(
                  context,
                  title: 'What should JARVIS remember?',
                  initial: settings.memory,
                  maxLength: 1000,
                  maxLines: 8,
                );
                if (value != null) await controller.setMemory(value);
              },
              child: Text(
                settings.memory.isEmpty
                    ? 'Nothing yet. Tap to add facts such as your role or how you like answers.'
                    : settings.memory,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModelPicker extends StatefulWidget {
  const _ModelPicker({required this.models, required this.current});
  final List<String> models;
  final String current;

  @override
  State<_ModelPicker> createState() => _ModelPickerState();
}

class _ModelPickerState extends State<_ModelPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final shown = widget.models
        .where((m) => m.toLowerCase().contains(_query))
        .toList();
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(Space4.l),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search models',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: shown.length,
              itemBuilder: (context, i) => ListTile(
                title: Text(shown[i]),
                trailing: shown[i] == widget.current
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.pop(context, shown[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
