import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'theme.dart';

/// Frosted surface. Use it for chrome (bars, rails, composers), not for every
/// card: each one costs a blur pass.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 0,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final corners = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: corners,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: t.glassFill,
            borderRadius: corners,
            border: Border.all(color: t.glassBorder, width: 0.8),
          ),
          // Ink drawn here is clipped to the rounded surface.
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    );
  }
}

/// The soft brand glow behind every screen. Painted once.
class Aurora extends StatelessWidget {
  const Aurora({super.key, required this.child, this.ai = false});
  final Widget child;
  final bool ai;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final a = ai ? Tokens.quantumCyan : Tokens.brandBlue;
    final b = ai ? Tokens.neuralViolet : Tokens.brandPink;
    Widget glow(Alignment at, Color color, double alpha) => Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: at,
            radius: 1.1,
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
    return ColoredBox(
      color: t.background,
      child: Stack(
        children: [
          RepaintBoundary(
            child: Stack(
              children: [
                glow(const Alignment(-1.1, -1), a, dark ? 0.20 : 0.14),
                glow(const Alignment(1.2, -0.3), b, dark ? 0.14 : 0.11),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Text people can select and copy. SelectableText is exposed to screen readers
/// on the web as an empty text field, so select around plain text instead.
class CopyableText extends StatelessWidget {
  const CopyableText(this.text, {super.key, this.style});
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) =>
      SelectionArea(child: Text(text, style: style));
}

/// Goes back, or home when the page was opened from a link or a refresh.
class BackOrHome extends StatelessWidget {
  const BackOrHome({super.key});

  @override
  Widget build(BuildContext context) => context.canPop()
      ? BackButton(onPressed: context.pop)
      : IconButton(
          tooltip: 'Home',
          icon: const Icon(Icons.home_outlined),
          onPressed: () => context.go('/home'),
        );
}

/// Keeps content readable on wide screens.
class Centered extends StatelessWidget {
  const Centered({super.key, required this.child, this.maxWidth = 680});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

class Card2 extends StatelessWidget {
  const Card2({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space4.l),
    this.onTap,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.surface.withValues(alpha: 0.88),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.m),
        side: BorderSide(color: t.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(Space4.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: context.tokens.blue),
          const SizedBox(height: Space4.l),
          Text(
            title,
            style: context.type.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Space4.s),
          Text(
            message,
            style: context.type.bodyMedium?.copyWith(
              color: context.tokens.textSoft,
            ),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: Space4.xl),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    ),
  );
}

/// One way to show loading, error and data for every async value.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => value.when(
    skipLoadingOnReload: true,
    skipLoadingOnRefresh: true,
    data: builder,
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (e, _) => EmptyState(
      icon: Icons.cloud_off_rounded,
      title: 'Could not load this',
      message: friendlyError(e),
      actionLabel: onRetry == null ? null : 'Try again',
      onAction: onRetry,
    ),
  );
}

class KxLogo extends StatelessWidget {
  const KxLogo({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: Image.asset(
      'assets/images/kx-logo.png',
      width: 32,
      height: 32,
      excludeFromSemantics: true,
    ),
  );
}

String friendlyError(Object e) {
  final text = e.toString();
  if (text.contains('permission-denied')) {
    return 'You do not have access to this.';
  }
  if (text.contains('unavailable') || text.contains('network')) {
    return 'Check your connection and try again.';
  }
  return text.replaceFirst('Exception: ', '');
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<void> copyText(BuildContext context, String text) =>
    guard(context, () async {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) showMessage(context, 'Copied');
    });

/// Runs an action and reports a failure instead of losing it silently.
Future<bool> guard(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    if (context.mounted) showMessage(context, friendlyError(e));
    return false;
  }
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  String action = 'Delete',
  bool danger = true,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: danger
                ? FilledButton.styleFrom(
                    backgroundColor: context.tokens.danger,
                    foregroundColor: context.tokens.background,
                  )
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

Future<String?> askText(
  BuildContext context, {
  required String title,
  String initial = '',
  String hint = '',
  String action = 'Save',
  int maxLength = 60,
  int maxLines = 1,
}) => showDialog<String>(
  context: context,
  builder: (_) =>
      _TextDialog(title, initial, hint, action, maxLength, maxLines),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog(
    this.title,
    this.initial,
    this.hint,
    this.action,
    this.maxLength,
    this.maxLines,
  );
  final String title, initial, hint, action;
  final int maxLength, maxLines;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text.trim());

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLength: widget.maxLength,
      maxLines: widget.maxLines,
      minLines: 1,
      decoration: InputDecoration(hintText: widget.hint),
      onSubmitted: widget.maxLines == 1 ? (_) => _submit() : null,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _submit, child: Text(widget.action)),
    ],
  );
}

/// An image stored as a media document.
class MediaImage extends ConsumerStatefulWidget {
  const MediaImage({
    super.key,
    this.id,
    this.media,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  }) : assert(id != null || media != null);

  final String? id;
  final MediaRef? media;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  ConsumerState<MediaImage> createState() => _MediaImageState();
}

class _MediaImageState extends ConsumerState<MediaImage> {
  late Future<Image> _image = _load();

  Future<Image> _load() async {
    final repo = ref.read(mediaRepoProvider);
    final bytes = widget.media != null
        ? await repo.loadRef(widget.media!)
        : await repo.load(widget.id!);
    return Image.memory(
      bytes,
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      gaplessPlayback: true,
    );
  }

  @override
  void didUpdateWidget(MediaImage old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id || old.media?.id != widget.media?.id) {
      _image = _load();
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Image>(
    future: _image,
    builder: (context, snap) =>
        snap.data ??
        Container(
          width: widget.width,
          height: widget.height ?? 200,
          color: context.tokens.surfaceHigh,
          child: Icon(
            snap.hasError ? Icons.broken_image_outlined : Icons.image_outlined,
            color: context.tokens.textFaint,
          ),
        ),
  );
}

class Avatar extends ConsumerWidget {
  const Avatar({
    super.key,
    required this.name,
    this.mediaId,
    this.size = 44,
    this.online = false,
    this.ring = false,
    this.group = false,
  });

  final String name;
  final String? mediaId;
  final double size;
  final bool online;
  final bool ring;
  final bool group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final initial = name.trim().isEmpty ? '?' : name.trim().characters.first;
    Widget face = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: Tokens.brandGradient,
      ),
      child: group && mediaId == null
          ? Icon(Icons.group_rounded, color: Colors.white, size: size * 0.5)
          : Text(
              initial.toUpperCase(),
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.4,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
    if (mediaId != null) {
      face = ClipOval(
        child: MediaImage(id: mediaId, width: size, height: size),
      );
    }
    if (ring) {
      face = Container(
        padding: const EdgeInsets.all(2.5),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [Tokens.brandPink, Tokens.neuralViolet, Tokens.brandBlue],
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: t.background,
          ),
          child: face,
        ),
      );
    }
    if (!online) return face;
    return Stack(
      children: [
        face,
        Positioned(
          right: 0,
          bottom: 0,
          child: Semantics(
            label: 'Online',
            child: Container(
              width: size * 0.27,
              height: size * 0.27,
              decoration: BoxDecoration(
                color: t.success,
                shape: BoxShape.circle,
                border: Border.all(color: t.background, width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Looks a profile up by id and builds with it.
class WithProfile extends ConsumerWidget {
  const WithProfile({super.key, required this.id, required this.builder});
  final String id;
  final Widget Function(BuildContext context, Profile? profile) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      builder(context, ref.watch(profileProvider(id)).valueOrNull);
}

String timeAgo(DateTime time) {
  final d = DateTime.now().difference(time);
  if (d.inSeconds < 60) return 'now';
  if (d.inMinutes < 60) return '${d.inMinutes}m';
  if (d.inHours < 24) return '${d.inHours}h';
  if (d.inDays < 7) return '${d.inDays}d';
  return '${time.day}/${time.month}/${time.year % 100}';
}

String clockTime(DateTime t) {
  final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$hour:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'AM' : 'PM'}';
}

String dayLabel(DateTime t) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  final now = DateTime.now();
  final days = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(t.year, t.month, t.day)).inDays;
  if (days == 0) return 'Today';
  if (days == 1) return 'Yesterday';
  return '${t.day} ${months[t.month - 1]} ${t.year}';
}
