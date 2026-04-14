import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_model.dart';
import '../models/group_model.dart';
import '../models/community_model.dart';
import '../models/group_invitation_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

// ─── Core Service Provider ──────────────────────────────────
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

// ─── Direct Chat Streams ────────────────────────────────────
final userChatsStreamProvider = StreamProvider<List<Chat>>((ref) {
  final user = ref.watch(firebaseAuthProvider).currentUser;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).getUserChatsStream(user.uid);
});

final chatStreamProvider = StreamProvider.family<Chat?, String>((ref, chatId) {
  return ref.watch(firestoreServiceProvider).getChatStream(chatId);
});

final chatMessagesStreamProvider = StreamProvider.family<List<Message>, String>((ref, chatId) {
  return ref.watch(firestoreServiceProvider).getChatMessagesStream(chatId);
});

// ─── Groups & Communities Streams ──────────────────────────
final userGroupsStreamProvider = StreamProvider<List<Group>>((ref) {
  final user = ref.watch(firebaseAuthProvider).currentUser;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).streamUserGroups(user.uid);
});

final userCommunitiesStreamProvider = StreamProvider<List<Community>>((ref) {
  final user = ref.watch(firebaseAuthProvider).currentUser;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).streamUserCommunities(user.uid);
});

// ─── Group Invitations Stream ───────────────────────────────
final groupInvitationsStreamProvider = StreamProvider<List<GroupInvitation>>((ref) {
  final user = ref.watch(firebaseAuthProvider).currentUser;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).streamGroupInvitations(user.uid);
});

// ─── Invitation Count (for inbox badge) ────────────────────
final pendingInvitationsCountProvider = Provider<int>((ref) {
  final invitations = ref.watch(groupInvitationsStreamProvider);
  return invitations.valueOrNull?.length ?? 0;
});
