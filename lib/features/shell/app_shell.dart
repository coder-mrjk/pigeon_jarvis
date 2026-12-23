import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/providers.dart';

const _destinations = [
  (icon: Icons.home_outlined, active: Icons.home_rounded, label: 'Home'),
  (
    icon: Icons.chat_bubble_outline_rounded,
    active: Icons.chat_bubble_rounded,
    label: 'Chats',
  ),
  (
    icon: Icons.auto_awesome_outlined,
    active: Icons.auto_awesome,
    label: 'Jarvis',
  ),
  (icon: Icons.hub_outlined, active: Icons.hub_rounded, label: 'Spaces'),
  (
    icon: Icons.person_outline_rounded,
    active: Icons.person_rounded,
    label: 'You',
  ),
];

/// Width at which the bottom bar becomes a side rail.
const wideBreakpoint = 900.0;

/// The five-tab frame: a floating glass bar on phones, a rail on wide screens.
/// Also keeps presence fresh and signs this device out if it is revoked.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  Timer? _heartbeat;
  StreamSubscription<Object?>? _sessions;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _heartbeat = Timer.periodic(const Duration(minutes: 2), (_) => _beat());
    Future.microtask(_start);
  }

  Future<void> _start() async {
    if (!mounted) return;
    final repo = ref.read(sessionRepoProvider);
    try {
      await repo.register();
      var seen = false;
      _sessions = repo.watch().listen((list) {
        final present = list.any((s) => s.id == repo.currentId);
        if (present) seen = true;
        if (seen && !present && repo.currentId != null) {
          repo.currentId = null;
          ref.read(sessionProvider.notifier).signOut();
        }
      });
    } catch (e) {
      debugPrint('Device registration failed: $e');
    }
    await _beat();
  }

  Future<void> _beat() async {
    if (!mounted) return;
    try {
      await ref.read(userRepoProvider).heartbeat();
    } catch (e) {
      debugPrint('Heartbeat failed: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _beat();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _heartbeat?.cancel();
    _sessions?.cancel();
    super.dispose();
  }

  void _go(int index) => widget.shell.goBranch(
    index,
    initialLocation: index == widget.shell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(uidProvider);
    final unread =
        ref
            .watch(chatsProvider)
            .valueOrNull
            ?.where((c) => c.isUnread(uid))
            .length ??
        0;
    final wide = MediaQuery.sizeOf(context).width >= wideBreakpoint;
    final index = widget.shell.currentIndex;
    final t = context.tokens;

    Widget icon(int i, bool active) {
      final d = _destinations[i];
      final child = Icon(
        active ? d.active : d.icon,
        color: active ? (i == 2 ? t.ai : t.blue) : t.textSoft,
      );
      return i == 1 && unread > 0
          ? Badge(
              label: Text('$unread'),
              backgroundColor: Tokens.badge,
              textColor: Colors.white,
              child: child,
            )
          : child;
    }

    if (wide) {
      return Aurora(
        ai: index == 2,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Row(
            children: [
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(Space4.m),
                  child: Glass(
                    radius: Radii.l,
                    child: NavigationRail(
                      backgroundColor: Colors.transparent,
                      labelType: NavigationRailLabelType.all,
                      selectedIndex: index,
                      onDestinationSelected: _go,
                      leading: Padding(
                        padding: const EdgeInsets.symmetric(vertical: Space4.m),
                        child: Image.asset(
                          'assets/images/pigeon_icon_hq.png',
                          width: 36,
                          semanticLabel: 'PIGEON',
                        ),
                      ),
                      destinations: [
                        for (var i = 0; i < _destinations.length; i++)
                          NavigationRailDestination(
                            icon: icon(i, false),
                            selectedIcon: icon(i, true),
                            label: Text(_destinations[i].label),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              // Each route's modal barrier hides whatever was painted before
              // it from screen readers. A container keeps that off the rail.
              Expanded(child: Semantics(container: true, child: widget.shell)),
            ],
          ),
        ),
      );
    }

    return Aurora(
      ai: index == 2,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: widget.shell,
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space4.m, 0, Space4.m, Space4.s),
            child: Glass(
              radius: Radii.l,
              child: SizedBox(
                height: 64,
                child: Row(
                  children: [
                    for (var i = 0; i < _destinations.length; i++)
                      Expanded(
                        child: Semantics(
                          selected: i == index,
                          button: true,
                          label: _destinations[i].label,
                          excludeSemantics: true,
                          child: InkWell(
                            onTap: () => _go(i),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                icon(i, i == index),
                                const SizedBox(height: 2),
                                Text(
                                  _destinations[i].label,
                                  style: context.type.bodySmall?.copyWith(
                                    fontSize: 11,
                                    fontWeight: i == index
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: i == index ? t.text : t.textSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
