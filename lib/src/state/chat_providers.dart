import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

// Provides a singleton instance of FirestoreService
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

// Provides a stream of all chats for the currently authenticated user
final userChatsStreamProvider = StreamProvider<List<Chat>>((ref) {
  final authService = ref.watch(firebaseAuthProvider);
  final user = authService.currentUser;
  
  if (user == null) {
    return Stream.value([]);
  }

  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getUserChatsStream(user.uid);
});

// Provides a stream of a specific chat's metadata
final chatStreamProvider = StreamProvider.family<Chat?, String>((ref, chatId) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getChatStream(chatId);
});

// Provides a parameterized stream for a specific chat's messages
final chatMessagesStreamProvider = StreamProvider.family<List<Message>, String>((ref, chatId) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getChatMessagesStream(chatId);
});
