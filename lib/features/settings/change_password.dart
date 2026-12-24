import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/auth_repo.dart';
import '../../data/providers.dart';

/// [adding] sets a first password on an account that signs in with Google.
Future<void> showChangePassword(
  BuildContext context, {
  bool adding = false,
}) async {
  final changed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ChangePassword(adding: adding),
  );
  if (changed == true && context.mounted) {
    showMessage(context, adding ? 'Password added.' : 'Password changed.');
  }
}

class _ChangePassword extends ConsumerStatefulWidget {
  const _ChangePassword({required this.adding});
  final bool adding;

  @override
  ConsumerState<_ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends ConsumerState<_ChangePassword> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _again = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _again.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final auth = ref.read(authRepoProvider);
      await (widget.adding
          ? auth.addPassword(_next.text)
          : auth.changePassword(_current.text, _next.text));
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = AuthRepo.isWrongPassword(e)
            ? 'The current password is not correct.'
            : AuthRepo.describe(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget field(
      TextEditingController controller,
      String label,
      String hint,
      String? Function(String) check,
    ) => Padding(
      padding: const EdgeInsets.only(top: Space4.m),
      child: TextFormField(
        controller: controller,
        obscureText: true,
        autofillHints: [hint],
        decoration: InputDecoration(labelText: label),
        validator: (v) => check(v ?? ''),
        onFieldSubmitted: (_) => _save(),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Space4.l, 0, Space4.l, Space4.l),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.adding ? 'Add a password' : 'Change password',
                  style: context.type.titleLarge,
                ),
                if (!widget.adding)
                  field(
                    _current,
                    'Current password',
                    AutofillHints.password,
                    (v) => v.isEmpty ? 'Enter your current password' : null,
                  ),
                field(
                  _next,
                  'New password',
                  AutofillHints.newPassword,
                  (v) => v.length < 8 ? 'Use at least 8 characters' : null,
                ),
                field(
                  _again,
                  'Repeat new password',
                  AutofillHints.newPassword,
                  (v) => v != _next.text ? 'The passwords do not match' : null,
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: Space4.m),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        _error!,
                        style: TextStyle(color: context.tokens.danger),
                      ),
                    ),
                  ),
                const SizedBox(height: Space4.l),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  child: Text(_busy ? 'Saving…' : 'Save password'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
