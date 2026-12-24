import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/auth_repo.dart';
import '../../data/crypto.dart';
import '../../data/kx_auth.dart';
import '../../data/providers.dart';
import '../../data/user_repo.dart';

/// Shared frame for the signed-out and setup screens.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space4.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Glass(
              radius: Radii.l,
              padding: const EdgeInsets.all(Space4.xl),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset(
                      'assets/images/pigeon_icon_hq.png',
                      height: 64,
                      semanticLabel: 'PIGEON',
                    ),
                    const SizedBox(height: Space4.l),
                    Text(
                      title,
                      style: context.type.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: Space4.s),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: context.type.bodyMedium?.copyWith(
                        color: context.tokens.textSoft,
                      ),
                    ),
                    const SizedBox(height: Space4.xl),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.busy,
    required this.label,
    required this.onPressed,
  });
  final bool busy;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : onPressed,
    child: busy
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label),
  );
}

/// The same button in every Karthix Labs app.
class KxButton extends StatelessWidget {
  const KxButton({super.key, required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: const Color(0xFF1D1B3A),
      foregroundColor: Colors.white,
      side: BorderSide(color: context.tokens.outline),
    ),
    onPressed: onPressed,
    icon: const KxLogo(),
    label: const Text('Sign in with KX'),
  );
}

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _creating = false;
  bool _busy = false;
  bool _hidden = true;
  String? _error;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      TextInput.finishAutofillContext();
    } catch (e) {
      if (mounted) setState(() => _error = AuthRepo.describe(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final auth = ref.read(authRepoProvider);
    _run(
      () => _creating
          ? auth.register(_identifier.text, _password.text)
          : auth.signIn(_identifier.text, _password.text),
    );
  }

  Future<void> _reset() async {
    final id = _identifier.text.trim();
    if (!AuthRepo.isEmail(id)) {
      setState(
        () => _error =
            'Type your email address first. For a KX ID, choose Sign in with KX.',
      );
      return;
    }
    await _run(() async {
      await ref.read(authRepoProvider).resetPassword(id);
      if (mounted) showMessage(context, 'Reset link sent to $id');
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final kx = ref.read(kxAuthProvider);
    return AuthScaffold(
      title: kx.joining
          ? 'Sign in to your account'
          : _creating
          ? 'Create your account'
          : 'Welcome to PIGEON',
      subtitle: kx.joining
          ? 'Use the email or Google account you already have on PIGEON. Your KX ID is then connected to it.'
          : 'Chat, share and think with JARVIS.',
      children: [
        if (kx.joining)
          TextButton(
            onPressed: () => setState(kx.cancelJoin),
            child: const Text('Cancel connecting'),
          )
        else ...[
          KxButton(
            onPressed: _busy
                ? null
                : () => _run(() => kx.signIn(create: _creating)),
          ),
          const SizedBox(height: Space4.m),
        ],
        OutlinedButton.icon(
          onPressed: _busy
              ? null
              : () => _run(ref.read(authRepoProvider).signInWithGoogle),
          icon: const Icon(Icons.account_circle_outlined),
          label: const Text('Continue with Google'),
        ),
        const SizedBox(height: Space4.l),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space4.m),
              child: Text('or use email', style: context.type.bodySmall),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: Space4.l),
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _identifier,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.email,
                ],
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  errorMaxLines: 2,
                ),
                validator: (v) => AuthRepo.isEmail(v ?? '')
                    ? null
                    : 'Enter an email address. For a KX ID, choose Sign in with KX.',
              ),
              const SizedBox(height: Space4.m),
              TextFormField(
                controller: _password,
                obscureText: _hidden,
                autofillHints: [
                  _creating
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Password',
                  suffixIcon: IconButton(
                    tooltip: _hidden ? 'Show password' : 'Hide password',
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  ),
                ),
                validator: (v) => (v ?? '').length < (_creating ? 8 : 1)
                    ? (_creating
                          ? 'Use at least 8 characters'
                          : 'Enter your password')
                    : null,
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: Space4.m),
          Semantics(
            liveRegion: true,
            child: Text(_error!, style: TextStyle(color: t.danger)),
          ),
        ],
        if (!_creating)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _busy ? null : _reset,
              child: const Text('Forgot password?'),
            ),
          )
        else
          const SizedBox(height: Space4.l),
        BusyButton(
          busy: _busy,
          label: _creating ? 'Create account' : 'Sign in',
          onPressed: _submit,
        ),
        const SizedBox(height: Space4.m),
        TextButton(
          onPressed: () => setState(() {
            _creating = !_creating;
            _error = null;
          }),
          child: Text(
            _creating ? 'I already have an account' : 'Create a new account',
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextButton(
              onPressed: () => context.push('/legal/privacy'),
              child: const Text('Privacy'),
            ),
            TextButton(
              onPressed: () => context.push('/legal/terms'),
              child: const Text('Terms'),
            ),
          ],
        ),
      ],
    );
  }
}

/// First run: pick a name and set up the encryption key.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _passphrase = TextEditingController();
  bool _busy = false;
  bool _isKx = false;
  String? _takenName;
  String? _error;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authRepoProvider).currentUser;
    _isKx = KxAuth.isKxUser(user?.uid ?? '');
    _name.text = user?.displayName ?? '';
    _suggest((user?.email ?? '').split('@').first);
    if (_isKx) _suggestFromKx();
  }

  void _suggest(String handle) => _username.text = handle
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9_]'), '')
      .characters
      .take(20)
      .toString();

  /// KX users have no email in Firebase. Someone with the same name on PIGEON
  /// may be this person, which only signing in to that account can prove.
  Future<void> _suggestFromKx() async {
    try {
      final name = await ref.read(kxAuthProvider).username();
      if (!mounted || name == null || _username.text.isNotEmpty) return;
      setState(() => _suggest(name));
      final wanted = _username.text;
      if (!usernamePattern.hasMatch(wanted)) return;
      final free = await ref.read(userRepoProvider).usernameAvailable(wanted);
      if (mounted && !free) setState(() => _takenName = wanted);
    } catch (e) {
      debugPrint('No username suggestion: $e');
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _passphrase.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final uid = ref.read(uidProvider);
      final users = ref.read(userRepoProvider);
      final store = ref.read(keyStoreProvider);
      final keys =
          await store.readIdentity(uid) ??
          await PigeonCrypto.generateIdentity();
      await users.createProfile(
        displayName: _name.text.trim(),
        username: _username.text.trim(),
        publicKey: keys.publicKey,
      );
      await store.writeIdentity(uid, keys);
      if (_passphrase.text.isNotEmpty) {
        await users.saveKeyBackup(
          await PigeonCrypto.backupIdentity(keys, _passphrase.text),
        );
      }
      await ref.read(sessionProvider.notifier).retry();
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'Set up your profile',
    subtitle: 'This is how people find you.',
    children: [
      if (_isKx) ...[
        Glass(
          padding: const EdgeInsets.all(Space4.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _takenName == null
                    ? 'Already on PIGEON?'
                    : '@$_takenName is already on PIGEON. Is it you?',
                style: context.type.titleSmall,
              ),
              const SizedBox(height: Space4.xs),
              const Text(
                'Sign in to that account once. After that, KX opens it too.',
              ),
              const SizedBox(height: Space4.m),
              OutlinedButton(
                onPressed: _busy ? null : ref.read(kxAuthProvider).joinExisting,
                child: const Text('Connect my account'),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space4.l),
      ],
      Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              maxLength: 50,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Display name'),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Enter your name' : null,
            ),
            TextFormField(
              controller: _username,
              maxLength: 20,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Username',
                prefixText: '@',
              ),
              validator: (v) => usernamePattern.hasMatch((v ?? '').trim())
                  ? null
                  : '3-20 characters: a-z, 0-9 and _',
            ),
            TextFormField(
              controller: _passphrase,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Recovery passphrase (recommended)',
                helperText:
                    'Unlocks your chats on another device. It cannot be recovered if you forget it.',
                helperMaxLines: 3,
              ),
              validator: (v) => (v ?? '').isNotEmpty && v!.length < 10
                  ? 'Use at least 10 characters, or leave it empty'
                  : null,
            ),
          ],
        ),
      ),
      if (_error != null) ...[
        const SizedBox(height: Space4.m),
        Text(_error!, style: TextStyle(color: context.tokens.danger)),
      ],
      const SizedBox(height: Space4.xl),
      BusyButton(busy: _busy, label: 'Finish setup', onPressed: _submit),
      TextButton(
        onPressed: () => ref.read(sessionProvider.notifier).signOut(),
        child: const Text('Sign out'),
      ),
    ],
  );
}

/// New device: restore the encryption key, or start over with a new one.
class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  final _passphrase = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _passphrase.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final users = ref.read(userRepoProvider);
      final backup = await users.keyBackup();
      if (backup == null) {
        setState(() => _error = 'No backup was saved for this account.');
        return;
      }
      final keys = await PigeonCrypto.restoreIdentity(backup, _passphrase.text);
      if (keys == null) {
        setState(() => _error = 'That passphrase is not correct.');
        return;
      }
      final uid = ref.read(uidProvider);
      await ref.read(keyStoreProvider).writeIdentity(uid, keys);
      await users.setPublicKey(keys.publicKey);
      await ref.read(sessionProvider.notifier).retry();
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startOver() async {
    final ok = await confirm(
      context,
      title: 'Start with a new key?',
      message: 'Messages sent before now will stay unreadable on this account.',
      action: 'Create new key',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    await guard(context, () async {
      final uid = ref.read(uidProvider);
      final keys = await PigeonCrypto.generateIdentity();
      await ref.read(keyStoreProvider).writeIdentity(uid, keys);
      await ref.read(userRepoProvider).setPublicKey(keys.publicKey);
      await ref.read(sessionProvider.notifier).retry();
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'Unlock your chats',
    subtitle:
        'Enter your recovery passphrase to read your messages on this device.',
    children: [
      TextField(
        controller: _passphrase,
        obscureText: true,
        onSubmitted: (_) => _restore(),
        decoration: InputDecoration(
          labelText: 'Recovery passphrase',
          errorText: _error,
        ),
      ),
      const SizedBox(height: Space4.l),
      BusyButton(busy: _busy, label: 'Unlock', onPressed: _restore),
      TextButton(
        onPressed: _busy ? null : _startOver,
        child: const Text('I do not have it'),
      ),
      TextButton(
        onPressed: () => ref.read(sessionProvider.notifier).signOut(),
        child: const Text('Sign out'),
      ),
    ],
  );
}

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(sessionProvider).error;
    return Scaffold(
      body: error == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/pigeon_icon_hq.png',
                    height: 96,
                    semanticLabel: 'PIGEON',
                  ),
                  const SizedBox(height: Space4.xl),
                  const CircularProgressIndicator(),
                ],
              ),
            )
          : EmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Could not sign you in',
              message: friendlyError(error),
              actionLabel: 'Try again',
              onAction: () => ref.read(sessionProvider.notifier).retry(),
            ),
    );
  }
}
