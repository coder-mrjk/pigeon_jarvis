import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/auth_repo.dart';
import '../../data/providers.dart';
import 'change_password.dart';

/// Every way into this one account. Connecting a second one means either opens
/// the same chats and profile.
class SignInMethodsScreen extends ConsumerStatefulWidget {
  const SignInMethodsScreen({super.key});

  @override
  ConsumerState<SignInMethodsScreen> createState() =>
      _SignInMethodsScreenState();
}

class _SignInMethodsScreenState extends ConsumerState<SignInMethodsScreen> {
  String? _kx;
  bool _loaded = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      await ref.read(authRepoProvider).reload();
      _kx = await ref.read(kxAuthProvider).username();
    } catch (_) {
      // Offline: show what this device already knows.
    }
    if (mounted) setState(() => _loaded = true);
  }

  Future<void> _run(Future<String?> Function() action) async {
    setState(() => _busy = true);
    String? message;
    try {
      message = await action();
    } catch (e) {
      message = AuthRepo.describe(e);
    }
    await _refresh();
    if (!mounted) return;
    setState(() => _busy = false);
    if (message != null) showMessage(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.read(authRepoProvider);
    final email = auth.currentUser?.email;
    // An unverified address may belong to someone else, so nothing can be
    // connected to it yet.
    final unverified = email != null && !auth.emailVerified;
    final ready = _loaded && !_busy;

    Widget button(String label, Future<String?> Function() action) =>
        OutlinedButton(
          onPressed: ready ? () => _run(action) : null,
          child: Text(label),
        );
    final done = Icon(
      Icons.check_circle_rounded,
      color: context.tokens.success,
      semanticLabel: 'Connected',
    );

    return Scaffold(
      appBar: AppBar(
        leading: const BackOrHome(),
        title: const Text('Sign-in methods'),
      ),
      body: Centered(
        child: ListView(
          padding: const EdgeInsets.all(Space4.l),
          children: [
            Text(
              'Connect more than one and each of them opens this same account.',
              style: context.type.bodyMedium?.copyWith(
                color: context.tokens.textSoft,
              ),
            ),
            const SizedBox(height: Space4.l),
            if (unverified) ...[
              Glass(
                padding: const EdgeInsets.all(Space4.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Verify your email first',
                      style: context.type.titleMedium,
                    ),
                    const SizedBox(height: Space4.xs),
                    Text(
                      'Open the link we sent to $email. Then you can connect other ways to sign in.',
                    ),
                    const SizedBox(height: Space4.m),
                    Wrap(
                      spacing: Space4.s,
                      runSpacing: Space4.s,
                      children: [
                        button('I have verified it', () async {
                          await auth.reload();
                          return auth.emailVerified
                              ? 'Email verified.'
                              : 'Not verified yet. Open the link in the email.';
                        }),
                        button('Send again', () async {
                          await auth.sendVerification();
                          return 'Link sent to $email';
                        }),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space4.l),
            ],
            Glass(
              child: Column(
                children: [
                  ListTile(
                    leading: const KxLogo(),
                    title: const Text('KX ID'),
                    subtitle: Text(_kx == null ? 'Not connected' : '@$_kx'),
                    trailing: _kx != null
                        ? done
                        : unverified
                        ? null
                        : button('Connect', () async {
                            final ok = await ref.read(kxAuthProvider).connect();
                            return ok ? 'KX ID connected.' : null;
                          }),
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.account_circle_outlined,
                      size: 32,
                    ),
                    title: const Text('Google'),
                    subtitle: Text(auth.googleEmail ?? 'Not connected'),
                    trailing: auth.googleEmail != null
                        ? done
                        : unverified
                        ? null
                        : button('Connect', () async {
                            final ok = await auth.connectGoogle();
                            return ok ? 'Google connected.' : null;
                          }),
                  ),
                  ListTile(
                    leading: const Icon(Icons.mail_outline_rounded, size: 32),
                    title: const Text('Email and password'),
                    subtitle: Text(
                      auth.hasPassword
                          ? email ?? ''
                          : email == null
                          ? 'Connect Google first, then add a password'
                          : 'Not connected',
                    ),
                    trailing: auth.hasPassword
                        ? OutlinedButton(
                            onPressed: ready
                                ? () => showChangePassword(context)
                                : null,
                            child: const Text('Change'),
                          )
                        : email == null || unverified
                        ? null
                        : OutlinedButton(
                            onPressed: ready
                                ? () async {
                                    await showChangePassword(
                                      context,
                                      adding: true,
                                    );
                                    await _refresh();
                                  }
                                : null,
                            child: const Text('Add'),
                          ),
                  ),
                ],
              ),
            ),
            if (!_loaded)
              const Padding(
                padding: EdgeInsets.all(Space4.xl),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
