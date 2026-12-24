import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_repo.dart';
import 'chat_repo.dart';
import 'crypto.dart';
import 'key_store.dart';
import 'kx_auth.dart';
import 'media_repo.dart';
import 'models.dart';
import 'post_repo.dart';
import 'session_repo.dart';
import 'social_repo.dart';
import 'space_repo.dart';
import 'user_repo.dart';

final firestoreProvider = Provider((_) => FirebaseFirestore.instance);
final authRepoProvider = Provider((_) => AuthRepo(FirebaseAuth.instance));

/// A message for whichever screen is open, for things that finish later.
final noticeProvider = StateProvider<String?>((_) => null);
final kxAuthProvider = Provider(
  (ref) => KxAuth(
    FirebaseAuth.instance,
    notify: (message) => ref.read(noticeProvider.notifier).state = message,
  ),
);
final keyStoreProvider = Provider((_) => KeyStore());

enum SessionStatus { loading, signedOut, needsProfile, needsUnlock, ready }

@immutable
class Session {
  const Session(this.status, {this.uid, this.keys, this.error});
  final SessionStatus status;
  final String? uid;
  final IdentityKeys? keys;
  final String? error;
}

/// Works out what the signed-in user still has to do before using the app.
class SessionController extends Notifier<Session> {
  StreamSubscription<User?>? _sub;

  @override
  Session build() {
    var disposed = false;
    ref.onDispose(() {
      disposed = true;
      _sub?.cancel();
    });
    // Coming back from KX Auth signs in first, so the sign-in page never shows.
    ref.read(kxAuthProvider).finishRedirect().then((_) {
      if (disposed) return;
      _sub = ref.read(authRepoProvider).changes.listen(_resolve);
    });
    return const Session(SessionStatus.loading);
  }

  Future<void> _resolve(User? user) async {
    if (user == null) {
      state = const Session(SessionStatus.signedOut);
      return;
    }
    try {
      await ref.read(kxAuthProvider).completeJoin(user);
      final users = UserRepo(ref.read(firestoreProvider), user.uid);
      final profile = await users.get(user.uid);
      final keys = await ref.read(keyStoreProvider).readIdentity(user.uid);
      if (profile == null) {
        state = Session(SessionStatus.needsProfile, uid: user.uid, keys: keys);
      } else if (keys == null || keys.publicKey != profile.publicKey) {
        state = Session(SessionStatus.needsUnlock, uid: user.uid);
      } else {
        state = Session(SessionStatus.ready, uid: user.uid, keys: keys);
      }
    } catch (e) {
      state = Session(SessionStatus.loading, uid: user.uid, error: '$e');
    }
  }

  Future<void> retry() => _resolve(ref.read(authRepoProvider).currentUser);

  Future<void> signOut() async {
    try {
      if (state.status == SessionStatus.ready) {
        await ref.read(sessionRepoProvider).removeCurrent();
      }
    } catch (e) {
      debugPrint('Could not remove session: $e');
    }
    await ref.read(authRepoProvider).signOut();
  }
}

final sessionProvider = NotifierProvider<SessionController, Session>(
  SessionController.new,
);

/// The signed-in user id. Screens that read it are only reachable when ready.
final uidProvider = Provider<String>(
  (ref) => ref.watch(sessionProvider.select((s) => s.uid)) ?? '',
);

final userRepoProvider = Provider(
  (ref) => UserRepo(ref.watch(firestoreProvider), ref.watch(uidProvider)),
);
final socialRepoProvider = Provider(
  (ref) => SocialRepo(ref.watch(firestoreProvider), ref.watch(uidProvider)),
);
final postRepoProvider = Provider(
  (ref) => PostRepo(ref.watch(firestoreProvider), ref.watch(uidProvider)),
);
final spaceRepoProvider = Provider(
  (ref) => SpaceRepo(ref.watch(firestoreProvider), ref.watch(uidProvider)),
);
final mediaRepoProvider = Provider(
  (ref) => MediaRepo(ref.watch(firestoreProvider), ref.watch(uidProvider)),
);
final sessionRepoProvider = Provider(
  (ref) => SessionRepo(ref.watch(firestoreProvider), ref.watch(uidProvider)),
);
final chatRepoProvider = Provider((ref) {
  final session = ref.watch(sessionProvider);
  return ChatRepo(
    ref.watch(firestoreProvider),
    ref.watch(uidProvider),
    session.keys!,
  );
});

// ─── Live data ──────────────────────────────────────────────

final profileProvider = StreamProvider.family<Profile?, String>(
  (ref, id) => ref.watch(userRepoProvider).watch(id),
);

final meProvider = Provider<Profile?>(
  (ref) => ref.watch(profileProvider(ref.watch(uidProvider))).valueOrNull,
);

final followingProvider = StreamProvider<List<Follow>>(
  (ref) => ref.watch(socialRepoProvider).watchFollowing(),
);

final blockedProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(socialRepoProvider).watchBlocked(),
);

final requestsProvider = StreamProvider<List<Follow>>(
  (ref) => ref.watch(socialRepoProvider).watchRequests(),
);

final notificationsProvider = StreamProvider<List<AppNotification>>(
  (ref) => ref.watch(socialRepoProvider).watchNotifications(),
);

final chatsProvider = StreamProvider<List<Chat>>(
  (ref) => ref.watch(chatRepoProvider).watchChats(),
);

final chatProvider = StreamProvider.autoDispose.family<Chat?, String>(
  (ref, id) => ref.watch(chatRepoProvider).watchChat(id),
);

final mySpacesProvider = StreamProvider<List<Space>>(
  (ref) => ref.watch(spaceRepoProvider).watchMine(),
);

/// Accepted follows, as ids. Feed and stories are built from these.
final followedIdsProvider = FutureProvider<List<String>>((ref) async {
  final follows = await ref.watch(followingProvider.future);
  return [
    for (final f in follows)
      if (f.accepted) f.target,
  ];
});

final feedProvider = FutureProvider.autoDispose<List<Post>>((ref) async {
  final ids = await ref.watch(followedIdsProvider.future);
  return ref.watch(postRepoProvider).feed(ids);
});

final storiesProvider = FutureProvider.autoDispose<List<Story>>((ref) async {
  final ids = await ref.watch(followedIdsProvider.future);
  return ref.watch(postRepoProvider).stories(ids);
});

final exploreProvider = FutureProvider.autoDispose<List<Post>>(
  (ref) => ref.watch(postRepoProvider).explore(),
);
