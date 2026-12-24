import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';

const _updated = 'December 2026';
const _contact = 'tonightgamermrjk@gmail.com';

const _privacy = [
  (
    'Who we are',
    'PIGEON™ is made by Jaikarthick T. S. of Karthix Labs. Contact: $_contact.',
  ),
  (
    'What we store',
    'Your email address or KX username, display name, username, bio, photo, posts, stories, comments, follows, spaces, chats, device names and last-seen time. Data is stored in Google Firebase (Authentication and Cloud Firestore).\n\nSigning in with KX happens on the KX Auth page, also run by Karthix Labs. PIGEON never sees your KX password. It receives your KX ID and username through a small service hosted on Vercel.',
  ),
  (
    'What is end-to-end encrypted',
    'Text, photos, voice messages and files in direct and group chats are encrypted on your device. We store only ciphertext. Member lists, timestamps, reactions, poll votes and group names are not encrypted. Spaces, posts, stories and comments are not end-to-end encrypted.\n\nPublic keys are delivered by our database, so compare safety numbers to confirm a chat is private. Messages do not have forward secrecy.',
  ),
  (
    'JARVIS',
    'JARVIS uses an API key you provide. The key is kept on your device and is never uploaded to us. Your prompts go directly from your device to the provider you choose (Google, OpenAI or OpenRouter) under their terms. Saved JARVIS conversations are stored in your account, readable by you, and are not end-to-end encrypted.\n\nIf you ask JARVIS about a chat, the recent messages are sent to your provider. We ask before doing that.',
  ),
  (
    'Your choices',
    'You can make your account private, block and report people, sign out other devices, and delete your account and its data from Settings. Comments and reactions you left on other people\'s posts, and messages you sent in groups or Spaces owned by others, remain there.',
  ),
  ('Sharing', 'We do not sell your data or show advertising.'),
];

const _terms = [
  (
    'Agreement',
    'By using PIGEON you agree to these terms. If you do not agree, do not use the app.',
  ),
  (
    'Your account',
    'Keep your password and recovery passphrase safe. We cannot recover a passphrase. KX passwords are reset on the KX Auth page. You are responsible for activity on your account.',
  ),
  (
    'Acceptable use',
    'Do not send spam, harass or threaten anyone, share illegal or harmful content, impersonate others, or try to break or overload the service. Accounts that do may be removed.',
  ),
  (
    'JARVIS and your keys',
    'You are responsible for your API key, any provider charges and what you do with AI output. AI answers can be wrong. Follow your provider\'s terms.',
  ),
  (
    'Your content',
    'You keep ownership of what you create. You allow us to store and deliver it so the app can work.',
  ),
  (
    'No warranty',
    'PIGEON is provided as is, without warranties, by a solo developer on a best-effort basis. To the extent the law allows, we are not liable for losses from using it.',
  ),
  (
    'Ownership',
    'PIGEON™, JARVIS™, the logos and the app are the property of Jaikarthick T. S. / Karthix Labs.',
  ),
];

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.doc});
  final String doc;

  @override
  Widget build(BuildContext context) {
    final terms = doc == 'terms';
    return Scaffold(
      appBar: AppBar(
        leading: const BackOrHome(),
        title: Text(terms ? 'Terms of Service' : 'Privacy Policy'),
      ),
      body: Centered(
        child: ListView(
          padding: const EdgeInsets.all(Space4.xl),
          children: [
            Text('Last updated: $_updated', style: context.type.bodySmall),
            for (final (title, body) in terms ? _terms : _privacy) ...[
              const SizedBox(height: Space4.xl),
              Text(title, style: context.type.titleMedium),
              const SizedBox(height: Space4.s),
              CopyableText(body, style: context.type.bodyLarge),
            ],
          ],
        ),
      ),
    );
  }
}
