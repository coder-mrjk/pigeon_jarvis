import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/account.dart';
import '../../data/crypto.dart';
import '../../data/providers.dart';
import '../../data/session_repo.dart';
import 'change_password.dart';

export 'legal.dart';

const appVersion = 'PV-3.0';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final keys = ref.read(sessionProvider).keys;
    if (keys == null) return;
    final passphrase = await askText(
      context,
      title: 'Recovery passphrase',
      hint: 'At least 10 characters',
      action: 'Save backup',
      maxLength: 100,
    );
    if (passphrase == null || !context.mounted) return;
    if (passphrase.length < 10) {
      showMessage(context, 'Use at least 10 characters.');
      return;
    }
    showMessage(context, 'Encrypting your backup…');
    await guard(context, () async {
      await ref
          .read(userRepoProvider)
          .saveKeyBackup(await PigeonCrypto.backupIdentity(keys, passphrase));
      if (context.mounted) {
        showMessage(context, 'Backup saved. Remember the passphrase.');
      }
    });
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(meProvider);
    final user = FirebaseAuth.instance.currentUser;
    if (profile == null || user == null) return;
    final typed = await askText(
      context,
      title: 'Type "${profile.username}" to delete your account',
      hint: 'This cannot be undone',
      action: 'Delete',
    );
    if (typed != profile.username || !context.mounted) return;
    await guard(context, () async {
      final deletion = AccountDeletion(ref.read(firestoreProvider), user);
      if (!await deletion.signedInRecently()) {
        throw Exception(
          'For your safety, sign out and sign in again, then delete.',
        );
      }
      // Deleting the device list would otherwise look like a remote sign-out
      // and end the session halfway through.
      final sessions = ref.read(sessionRepoProvider);
      final keyStore = ref.read(keyStoreProvider);
      sessions.currentId = null;
      try {
        await deletion.run(profile.username);
      } catch (_) {
        await sessions.register();
        rethrow;
      }
      await keyStore.wipe();
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider);
    final mode = ref.watch(themeModeProvider);
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(
        Space4.l,
        Space4.xl,
        Space4.l,
        Space4.s,
      ),
      child: Text(text, style: context.type.titleMedium),
    );
    Widget link(
      IconData icon,
      String title,
      String route, {
      String? subtitle,
    }) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => context.push(route),
    );

    return Scaffold(
      appBar: AppBar(
        leading: const BackOrHome(),
        title: const Text('Settings'),
      ),
      body: Centered(
        child: ListView(
          padding: const EdgeInsets.only(bottom: Space4.xxl),
          children: [
            heading('Appearance'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space4.l),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('System')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                ],
                selected: {mode},
                onSelectionChanged: (s) =>
                    ref.read(themeModeProvider.notifier).set(s.first),
              ),
            ),
            heading('Privacy and security'),
            SwitchListTile(
              secondary: const Icon(Icons.lock_outline_rounded),
              title: const Text('Private account'),
              subtitle: const Text(
                'Only approved followers see your posts and stories',
              ),
              value: me?.isPrivate ?? false,
              onChanged: me == null
                  ? null
                  : (v) => guard(
                      context,
                      () => ref.read(userRepoProvider).setPrivate(v),
                    ),
            ),
            ListTile(
              leading: const Icon(Icons.key_rounded),
              title: const Text('Back up encryption key'),
              subtitle: const Text('Needed to read your chats on a new device'),
              onTap: () => _backup(context, ref),
            ),
            if (ref.read(authRepoProvider).hasPassword)
              ListTile(
                leading: const Icon(Icons.password_rounded),
                title: const Text('Change password'),
                onTap: () => showChangePassword(context),
              ),
            link(Icons.devices_rounded, 'Linked devices', '/settings/devices'),
            link(Icons.block_rounded, 'Blocked accounts', '/settings/blocked'),
            heading('JARVIS'),
            link(
              Icons.auto_awesome,
              'AI provider, key and memory',
              '/settings/jarvis',
            ),
            heading('About'),
            link(Icons.shield_outlined, 'Privacy Policy', '/legal/privacy'),
            link(
              Icons.description_outlined,
              'Terms of Service',
              '/legal/terms',
            ),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('PIGEON™ $appVersion'),
              subtitle: const Text(
                '© 2025–2026 Jaikarthick T. S. · Karthix Labs',
              ),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'PIGEON',
                applicationVersion: appVersion,
              ),
            ),
            heading('Account'),
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text('Sign out'),
              onTap: () async {
                if (!await confirm(
                  context,
                  title: 'Sign out?',
                  message: 'Your chats stay unlocked on this device.',
                  action: 'Sign out',
                )) {
                  return;
                }
                await ref.read(sessionProvider.notifier).signOut();
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete_forever_outlined,
                color: context.tokens.danger,
              ),
              title: Text(
                'Delete account',
                style: TextStyle(color: context.tokens.danger),
              ),
              onTap: () => _delete(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

class DevicesScreen extends ConsumerStatefulWidget {
  const DevicesScreen({super.key});

  @override
  ConsumerState<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends ConsumerState<DevicesScreen> {
  late final Stream<List<DeviceSession>> _stream = ref
      .read(sessionRepoProvider)
      .watch();

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(sessionRepoProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const BackOrHome(),
        title: const Text('Linked devices'),
      ),
      body: StreamBuilder<List<DeviceSession>>(
        stream: _stream,
        builder: (context, snap) {
          final list = snap.data;
          if (list == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return Centered(
            child: ListView(
              children: [
                for (final s in list)
                  ListTile(
                    leading: Icon(
                      s.platform == 'web'
                          ? Icons.language_rounded
                          : Icons.phone_android_rounded,
                    ),
                    title: Text(s.name),
                    subtitle: Text(
                      s.id == repo.currentId
                          ? 'This device'
                          : 'Last active: ${timeAgo(s.lastActive)}',
                    ),
                    trailing: s.id == repo.currentId
                        ? null
                        : TextButton(
                            onPressed: () =>
                                guard(context, () => repo.revoke(s.id)),
                            child: const Text('Sign out'),
                          ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(Space4.l),
                  child: Text(
                    'Signing a device out ends its session while PIGEON is running there. If a device was lost, also change your password.',
                    style: context.type.bodySmall,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class BlockedScreen extends ConsumerWidget {
  const BlockedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      leading: const BackOrHome(),
      title: const Text('Blocked accounts'),
    ),
    body: AsyncView(
      value: ref.watch(blockedProvider),
      builder: (ids) => ids.isEmpty
          ? const EmptyState(
              icon: Icons.block_rounded,
              title: 'No one blocked',
              message: 'Blocked people cannot message you.',
            )
          : Centered(
              child: ListView(
                children: [
                  for (final id in ids)
                    WithProfile(
                      id: id,
                      builder: (context, p) => ListTile(
                        leading: Avatar(
                          name: p?.displayName ?? '',
                          mediaId: p?.avatarId,
                        ),
                        title: Text(p?.displayName ?? 'Deleted account'),
                        subtitle: Text('@${p?.username ?? ''}'),
                        trailing: OutlinedButton(
                          onPressed: () => guard(
                            context,
                            () => ref.read(socialRepoProvider).unblock(id),
                          ),
                          child: const Text('Unblock'),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    ),
  );
}
