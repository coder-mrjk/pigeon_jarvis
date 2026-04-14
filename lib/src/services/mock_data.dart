import '../models/user_model.dart';
import '../models/chat_model.dart';
import '../models/group_model.dart';
import '../models/community_model.dart';
import '../models/ai_models.dart';

/// PIGEON™ — Mock Data Provider
/// Comprehensive demo data for all screens during UI development.
class MockData {
  MockData._();

  // ─── Current User ───────────────────────────────
  static const currentUserId = 'user_self';

  static final currentUser = PigeonUser(
    id: currentUserId,
    displayName: 'Jaikarthick',
    username: 'jaikarthick',
    email: 'jai@pigeon.app',
    bio: 'Building PIGEON™ — the future of messaging 🕊️',
    aboutMe: 'Full-stack Flutter developer passionate about AI-first communication platforms.',
    avatarType: 'emoji',
    avatarValue: '👨🏽‍💻',
    bannerColor: '#3B8EFF',
    pronouns: 'he/him',
    location: 'Chennai, India',
    website: 'pigeon.app',
    joinedAt: DateTime(2025, 1, 1),
    lastSeen: DateTime.now(),
    isOnline: true,
    badges: ['verified', 'early_adopter', 'power_user'],
    socialLinks: {'github': 'coder-mrjk', 'twitter': 'jaikarthick'},
    profileViews: 1247,
    followers: ['user_1', 'user_2', 'user_3', 'user_4', 'user_5'],
    following: ['user_1', 'user_2', 'user_3'],
    isVerified: true,
  );

  // ─── Demo Users ─────────────────────────────────
  static final List<PigeonUser> users = [
    PigeonUser(
      id: 'user_1',
      displayName: 'Arjun Mehta',
      username: 'arjun',
      email: 'arjun@mail.com',
      bio: 'Flutter enthusiast & open source contributor',
      avatarType: 'color',
      avatarValue: '#3B8EFF',
      joinedAt: DateTime(2025, 2, 15),
      lastSeen: DateTime.now().subtract(const Duration(minutes: 2)),
      isOnline: true,
      badges: ['verified'],
      isVerified: true,
    ),
    PigeonUser(
      id: 'user_2',
      displayName: 'Priya Sharma',
      username: 'priya',
      email: 'priya@mail.com',
      bio: 'UX designer creating beautiful experiences ✨',
      avatarType: 'emoji',
      avatarValue: '👩🏽‍🎨',
      joinedAt: DateTime(2025, 3, 1),
      lastSeen: DateTime.now().subtract(const Duration(hours: 1)),
      isOnline: false,
      badges: ['early_adopter'],
    ),
    PigeonUser(
      id: 'user_3',
      displayName: 'Ravi Kumar',
      username: 'ravi',
      email: 'ravi@mail.com',
      bio: 'AI researcher @ Google DeepMind',
      avatarType: 'color',
      avatarValue: '#00D4FF',
      joinedAt: DateTime(2025, 3, 10),
      lastSeen: DateTime.now().subtract(const Duration(minutes: 30)),
      isOnline: true,
      badges: ['power_user', 'ai_expert'],
    ),
    PigeonUser(
      id: 'user_4',
      displayName: 'Ananya Iyer',
      username: 'ananya',
      email: 'ananya@mail.com',
      bio: 'Full stack dev & coffee addict ☕',
      avatarType: 'emoji',
      avatarValue: '👩🏽‍💻',
      joinedAt: DateTime(2025, 4, 5),
      lastSeen: DateTime.now().subtract(const Duration(hours: 3)),
      isOnline: false,
    ),
    PigeonUser(
      id: 'user_5',
      displayName: 'Vikram Singh',
      username: 'vikram',
      email: 'vikram@mail.com',
      bio: 'Building the future, one commit at a time',
      avatarType: 'color',
      avatarValue: '#7C5CFF',
      joinedAt: DateTime(2025, 5, 20),
      lastSeen: DateTime.now().subtract(const Duration(days: 1)),
      isOnline: false,
      badges: ['early_adopter'],
    ),
    PigeonUser(
      id: 'user_6',
      displayName: 'Deepa Nair',
      username: 'deepa',
      email: 'deepa@mail.com',
      bio: 'Product manager & startup advisor',
      avatarType: 'emoji',
      avatarValue: '📈',
      joinedAt: DateTime(2025, 6, 1),
      lastSeen: DateTime.now().subtract(const Duration(minutes: 15)),
      isOnline: true,
    ),
  ];

  static PigeonUser getUserById(String id) {
    if (id == currentUserId) return currentUser;
    return users.firstWhere((u) => u.id == id, orElse: () => users.first);
  }

  // ─── Demo Chats ─────────────────────────────────
  static final List<Chat> chats = [
    Chat(
      id: 'chat_1',
      members: [currentUserId, 'user_1'],
      createdAt: DateTime(2025, 6, 1),
      lastMessage: 'Bro the new Glass UI is insane 🔥',
      lastMessageAt: DateTime.now().subtract(const Duration(minutes: 3)),
      lastMessageSenderId: 'user_1',
      unreadCounts: {currentUserId: 2},
    ),
    Chat(
      id: 'chat_2',
      members: [currentUserId, 'user_2'],
      createdAt: DateTime(2025, 6, 5),
      lastMessage: 'Can you review the new design mockups?',
      lastMessageAt: DateTime.now().subtract(const Duration(minutes: 25)),
      lastMessageSenderId: 'user_2',
      unreadCounts: {currentUserId: 1},
    ),
    Chat(
      id: 'chat_3',
      members: [currentUserId, 'user_3'],
      createdAt: DateTime(2025, 6, 10),
      lastMessage: 'JARVIS integration is looking solid 🤖',
      lastMessageAt: DateTime.now().subtract(const Duration(hours: 1)),
      lastMessageSenderId: currentUserId,
    ),
    Chat(
      id: 'chat_4',
      members: [currentUserId, 'user_4'],
      createdAt: DateTime(2025, 6, 15),
      lastMessage: 'Pushed the fix for the routing issue',
      lastMessageAt: DateTime.now().subtract(const Duration(hours: 3)),
      lastMessageSenderId: 'user_4',
    ),
    Chat(
      id: 'chat_5',
      members: [currentUserId, 'user_5'],
      createdAt: DateTime(2025, 6, 20),
      lastMessage: 'Let\'s ship v1 this week 🚀',
      lastMessageAt: DateTime.now().subtract(const Duration(days: 1)),
      lastMessageSenderId: currentUserId,
    ),
    Chat(
      id: 'chat_6',
      members: [currentUserId, 'user_6'],
      createdAt: DateTime(2025, 7, 1),
      lastMessage: 'The community feature is a great idea',
      lastMessageAt: DateTime.now().subtract(const Duration(days: 2)),
      lastMessageSenderId: 'user_6',
    ),
    // WhatsApp Community Channels
    Chat(
      id: 'ch_1',
      type: 'community_group',
      parentCommunityId: 'comm_1',
      isAnnouncement: true,
      memberRoles: {currentUserId: 'creator', 'user_1': 'admin'},
      members: [currentUserId, 'user_1', 'user_2', 'user_3', 'user_4', 'user_5', 'user_6'],
      createdAt: DateTime(2025, 1, 1),
      lastMessage: 'PIGEON v1 launch date confirmed!',
      lastMessageAt: DateTime.now().subtract(const Duration(hours: 6)),
      lastMessageSenderId: currentUserId,
    ),
    Chat(
      id: 'ch_2',
      type: 'community_group',
      parentCommunityId: 'comm_1',
      memberRoles: {currentUserId: 'creator', 'user_4': 'member'},
      members: [currentUserId, 'user_1', 'user_2', 'user_3', 'user_4', 'user_5', 'user_6'],
      createdAt: DateTime(2025, 1, 1),
      lastMessage: 'The new glass theme is beautiful',
      lastMessageAt: DateTime.now().subtract(const Duration(minutes: 30)),
      lastMessageSenderId: 'user_4',
      unreadCounts: {currentUserId: 5},
    ),
  ];

  static String getChatPartnerName(Chat chat) {
    final partnerId = chat.members.firstWhere((m) => m != currentUserId);
    return getUserById(partnerId).displayName;
  }

  static PigeonUser getChatPartner(Chat chat) {
    final partnerId = chat.members.firstWhere((m) => m != currentUserId);
    return getUserById(partnerId);
  }

  // ─── Demo Messages ──────────────────────────────
  static List<Message> getMessagesForChat(String chatId) {
    final now = DateTime.now();
    switch (chatId) {
      case 'chat_1':
        return [
          Message(id: 'm1', chatId: chatId, senderId: currentUserId, content: 'Hey! check out the new Glass UI components', timestamp: now.subtract(const Duration(minutes: 30)), deliveryStatus: DeliveryStatus.read),
          Message(id: 'm2', chatId: chatId, senderId: 'user_1', content: 'Whoa, these look incredible! The blur effects are so clean', timestamp: now.subtract(const Duration(minutes: 28))),
          Message(id: 'm3', chatId: chatId, senderId: currentUserId, content: 'Right? The GlassCard with the backdrop filter gives it that premium Apple Tahoe vibe', timestamp: now.subtract(const Duration(minutes: 25)), deliveryStatus: DeliveryStatus.read),
          Message(id: 'm4', chatId: chatId, senderId: 'user_1', content: 'Love the AMOLED black base. Looks amazing on my OLED screen', timestamp: now.subtract(const Duration(minutes: 20))),
          Message(id: 'm5', chatId: chatId, senderId: currentUserId, content: 'That\'s the goal — true blacks with glass overlays. Material 3 done right 💎', timestamp: now.subtract(const Duration(minutes: 15)), deliveryStatus: DeliveryStatus.read, reactions: {'🔥': ['user_1'], '💯': ['user_1']}),
          Message(id: 'm6', chatId: chatId, senderId: 'user_1', content: 'When are you adding the message reactions? Those glass pills look sick in the spec', timestamp: now.subtract(const Duration(minutes: 10))),
          Message(id: 'm7', chatId: chatId, senderId: currentUserId, content: 'Working on it now. The emoji + bounce animation will be chef\'s kiss 🤌', timestamp: now.subtract(const Duration(minutes: 7)), deliveryStatus: DeliveryStatus.delivered),
          Message(id: 'm8', chatId: chatId, senderId: 'user_1', content: 'Bro the new Glass UI is insane 🔥', timestamp: now.subtract(const Duration(minutes: 3))),
        ];
      case 'chat_2':
        return [
          Message(id: 'm20', chatId: chatId, senderId: 'user_2', content: 'Hi! I finished the new mockups for the profile screen', timestamp: now.subtract(const Duration(hours: 2))),
          Message(id: 'm21', chatId: chatId, senderId: currentUserId, content: 'Awesome, send them over!', timestamp: now.subtract(const Duration(hours: 1, minutes: 50)), deliveryStatus: DeliveryStatus.read),
          Message(id: 'm22', chatId: chatId, senderId: 'user_2', content: 'I added the badge system and the glass profile card. The gradient banner looks so good', timestamp: now.subtract(const Duration(hours: 1, minutes: 30))),
          Message(id: 'm23', chatId: chatId, senderId: currentUserId, content: 'This is exactly what I envisioned. The depth layering is perfect', timestamp: now.subtract(const Duration(hours: 1)), deliveryStatus: DeliveryStatus.read),
          Message(id: 'm24', chatId: chatId, senderId: 'user_2', content: 'Can you review the new design mockups?', timestamp: now.subtract(const Duration(minutes: 25))),
        ];
      case 'chat_3':
        return [
          Message(id: 'm30', chatId: chatId, senderId: 'user_3', content: 'I\'ve been testing Gemini 1.5 Pro for the JARVIS responses', timestamp: now.subtract(const Duration(hours: 3))),
          Message(id: 'm31', chatId: chatId, senderId: currentUserId, content: 'How\'s the latency looking?', timestamp: now.subtract(const Duration(hours: 2, minutes: 50)), deliveryStatus: DeliveryStatus.read),
          Message(id: 'm32', chatId: chatId, senderId: 'user_3', content: 'Under 1.5s for streaming start. Flash is even faster at ~800ms', timestamp: now.subtract(const Duration(hours: 2, minutes: 30))),
          Message(id: 'm33', chatId: chatId, senderId: currentUserId, content: 'Perfect. The user-owned key model means they get the fastest tier available', timestamp: now.subtract(const Duration(hours: 2)), deliveryStatus: DeliveryStatus.read),
          Message(id: 'm34', chatId: chatId, senderId: currentUserId, content: 'JARVIS integration is looking solid 🤖', timestamp: now.subtract(const Duration(hours: 1)), deliveryStatus: DeliveryStatus.read),
        ];
      default:
        return [
          Message(id: 'mdefault1', chatId: chatId, senderId: currentUserId, content: 'Hey there!', timestamp: now.subtract(const Duration(hours: 5)), deliveryStatus: DeliveryStatus.read),
          Message(id: 'mdefault2', chatId: chatId, senderId: 'user_4', content: 'Hi! How\'s the project going?', timestamp: now.subtract(const Duration(hours: 4))),
          Message(id: 'mdefault3', chatId: chatId, senderId: currentUserId, content: 'Making great progress! Almost done with the core messaging', timestamp: now.subtract(const Duration(hours: 3)), deliveryStatus: DeliveryStatus.read),
        ];
    }
  }

  // ─── Demo Groups ────────────────────────────────
  static final List<Group> groups = [
    Group(
      id: 'group_1',
      groupName: 'PIGEON Dev Team',
      description: 'Core development team for PIGEON™. Ship fast, ship beautiful.',
      avatarType: 'emoji',
      avatarValue: '🛠️',
      ownerId: currentUserId,
      admins: [currentUserId, 'user_1'],
      members: [currentUserId, 'user_1', 'user_2', 'user_3', 'user_4'],
      createdAt: DateTime(2025, 1, 15),
      tags: ['Work', 'Tech'],
      lastMessage: 'Arjun: Sprint review at 4pm today',
      lastMessageAt: DateTime.now().subtract(const Duration(minutes: 45)),
      memberCount: 5,
    ),
    Group(
      id: 'group_2',
      groupName: 'Flutter India 🇮🇳',
      description: 'India\'s largest Flutter developer community group',
      avatarType: 'emoji',
      avatarValue: '💙',
      ownerId: 'user_3',
      admins: ['user_3', 'user_1'],
      members: [currentUserId, 'user_1', 'user_2', 'user_3', 'user_4', 'user_5', 'user_6'],
      createdAt: DateTime(2025, 2, 1),
      tags: ['Tech', 'Friends'],
      lastMessage: 'Check out the new Impeller performance benchmarks!',
      lastMessageAt: DateTime.now().subtract(const Duration(hours: 2)),
      memberCount: 342,
    ),
    Group(
      id: 'group_3',
      groupName: 'AI Builders Club',
      description: 'Exploring Gemini, GPT, and building with AI APIs',
      avatarType: 'emoji',
      avatarValue: '🤖',
      ownerId: 'user_3',
      admins: ['user_3'],
      members: [currentUserId, 'user_3', 'user_5'],
      createdAt: DateTime(2025, 4, 1),
      tags: ['Tech'],
      lastMessage: 'Ravi: New context window sizes are game-changing',
      lastMessageAt: DateTime.now().subtract(const Duration(hours: 5)),
      memberCount: 128,
    ),
    Group(
      id: 'group_4',
      groupName: 'Weekend Hangout',
      description: 'Planning weekend activities and trips 🎉',
      avatarType: 'emoji',
      avatarValue: '🎉',
      ownerId: 'user_2',
      admins: ['user_2'],
      members: [currentUserId, 'user_1', 'user_2', 'user_4', 'user_6'],
      createdAt: DateTime(2025, 5, 1),
      tags: ['Friends'],
      lastMessage: 'Let\'s plan the beach trip for next Saturday',
      lastMessageAt: DateTime.now().subtract(const Duration(days: 1)),
      memberCount: 5,
    ),
  ];

  // ─── Demo Communities ───────────────────────────
  static final List<Community> communities = [
    Community(
      id: 'comm_1',
      communityName: 'PIGEON™ Official',
      description: 'Welcome to the official PIGEON community. Get updates, share feedback, and connect with the team.',
      rules: ['Be respectful', 'No spam', 'Keep discussions on-topic', 'Report bugs in #bug-reports'],
      ownerId: currentUserId,
      admins: [currentUserId, 'user_1'],
      members: [currentUserId, 'user_1', 'user_2', 'user_3', 'user_4', 'user_5', 'user_6'],
      isPublic: true,
      createdAt: DateTime(2025, 1, 1),
      categories: ['General', 'Development', 'Design', 'Bug Reports'],
      memberCount: 1024,
      avatarEmoji: '🌟',
      accentColor: '#3B8EFF',
    ),
    Community(
      id: 'comm_2',
      communityName: 'Flutter Developers',
      description: 'A community for Flutter/Dart developers worldwide. Share projects, ask questions, help each other.',
      ownerId: 'user_3',
      isPublic: true,
      createdAt: DateTime(2025, 3, 1),
      categories: ['General', 'Help', 'Showcase', 'Resources'],
      memberCount: 5680,
      avatarEmoji: '💙',
      accentColor: '#00D4FF',
    ),
    Community(
      id: 'comm_3',
      communityName: 'AI & Machine Learning',
      description: 'Discuss the latest in AI, machine learning, LLMs, and building intelligent applications.',
      ownerId: 'user_3',
      isPublic: true,
      createdAt: DateTime(2025, 4, 1),
      categories: ['General', 'Research', 'Projects', 'News'],
      memberCount: 3200,
      avatarEmoji: '🧠',
      accentColor: '#7C5CFF',
    ),
  ];

  static List<Channel> getChannelsForCommunity(String communityId) {
    final now = DateTime.now();
    switch (communityId) {
      case 'comm_1':
        return [
          Channel(id: 'ch_1', communityId: communityId, channelName: '📢 Announcements', category: 'General', isAnnouncement: true, createdAt: DateTime(2025, 1, 1), lastMessage: 'PIGEON v1 launch date confirmed!', lastMessageAt: now.subtract(const Duration(hours: 6))),
          Channel(id: 'ch_2', communityId: communityId, channelName: '💬 General Chat', category: 'General', createdAt: DateTime(2025, 1, 1), lastMessage: 'The new glass theme is beautiful', lastMessageAt: now.subtract(const Duration(minutes: 30)), unreadCounts: {currentUserId: 5}),
          Channel(id: 'ch_3', communityId: communityId, channelName: '🛠 Development', category: 'Development', createdAt: DateTime(2025, 1, 1), lastMessage: 'PR merged: message reactions', lastMessageAt: now.subtract(const Duration(hours: 2))),
          Channel(id: 'ch_4', communityId: communityId, channelName: '🎨 Design', category: 'Design', createdAt: DateTime(2025, 1, 1), lastMessage: 'Updated the color tokens doc', lastMessageAt: now.subtract(const Duration(hours: 4))),
          Channel(id: 'ch_5', communityId: communityId, channelName: '🐛 Bug Reports', category: 'Bug Reports', createdAt: DateTime(2025, 1, 1), lastMessage: 'iOS keyboard overlap fixed', lastMessageAt: now.subtract(const Duration(days: 1)), unreadCounts: {currentUserId: 2}),
        ];
      default:
        return [
          Channel(id: 'ch_gen', communityId: communityId, channelName: '💬 General', category: 'General', createdAt: DateTime(2025, 3, 1), lastMessage: 'Welcome to the community!', lastMessageAt: now.subtract(const Duration(hours: 1))),
          Channel(id: 'ch_help', communityId: communityId, channelName: '❓ Help', category: 'Help', createdAt: DateTime(2025, 3, 1), lastMessage: 'How do I get started?', lastMessageAt: now.subtract(const Duration(hours: 3))),
          Channel(id: 'ch_show', communityId: communityId, channelName: '🎯 Showcase', category: 'Showcase', createdAt: DateTime(2025, 3, 1), lastMessage: 'Check out my new project', lastMessageAt: now.subtract(const Duration(days: 1))),
        ];
    }
  }

  // ─── Demo AI Threads ────────────────────────────
  static final List<AIThread> aiThreads = [
    AIThread(
      id: 'ai_1',
      threadName: 'Flutter Architecture Help',
      provider: AIProvider.gemini,
      isPinned: true,
      createdAt: DateTime(2025, 6, 1),
      lastUsed: DateTime.now().subtract(const Duration(hours: 1)),
      personaMode: PersonaMode.professional,
      messages: [
        AIMessage(id: 'aim1', role: 'user', content: 'What\'s the best state management approach for a messaging app in Flutter?', timestamp: DateTime.now().subtract(const Duration(hours: 2))),
        AIMessage(id: 'aim2', role: 'assistant', content: 'For a messaging app like PIGEON, I\'d recommend a **layered approach** using Riverpod:\n\n1. **UI State** — `StateNotifier` for screen-level state (selected messages, compose bar)\n2. **Data State** — `StreamProvider` for real-time Firestore listeners\n3. **Auth State** — `StateNotifierProvider` for auth flow\n\nRiverpod excels here because of its compile-time safety and the ability to scope providers precisely.', timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 55)), provider: 'gemini'),
      ],
      totalTokens: 1250,
    ),
    AIThread(
      id: 'ai_2',
      threadName: 'Code Review Assistant',
      provider: AIProvider.auto,
      createdAt: DateTime(2025, 6, 10),
      lastUsed: DateTime.now().subtract(const Duration(hours: 5)),
      personaMode: PersonaMode.professional,
      messages: [
        AIMessage(id: 'aim3', role: 'user', content: 'Review this Firestore query for performance issues', timestamp: DateTime.now().subtract(const Duration(hours: 6))),
        AIMessage(id: 'aim4', role: 'assistant', content: 'I see a few potential issues with your query:\n\n1. **Missing index** — the compound `where` + `orderBy` needs a composite index\n2. **No pagination** — loading all messages at once will be slow for large chats\n3. **Consider** using `limit()` with cursor-based pagination\n\nHere\'s an optimized version...', timestamp: DateTime.now().subtract(const Duration(hours: 5, minutes: 55)), provider: 'gemini'),
      ],
      totalTokens: 890,
    ),
    AIThread(
      id: 'ai_3',
      threadName: 'Creative Writing',
      provider: AIProvider.gpt,
      createdAt: DateTime(2025, 6, 15),
      lastUsed: DateTime.now().subtract(const Duration(days: 1)),
      personaMode: PersonaMode.creative,
      messages: [
        AIMessage(id: 'aim5', role: 'user', content: 'Write a short poem about building a messaging app', timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 2))),
        AIMessage(id: 'aim6', role: 'assistant', content: '*Bits and bytes in endless streams,*\n*Glass and glow and midnight dreams,*\n*Messages that fly like wings,*\n*A pigeon carries what the heart brings.*\n\n*Through clouds of code and lines of fire,*\n*We build the bridge of deep desire —*\n*To speak, to share, to be as one,*\n*A conversation, never done.* 🕊️', timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 1, minutes: 55)), provider: 'gpt'),
      ],
      totalTokens: 420,
    ),
    AIThread(
      id: 'ai_4',
      threadName: 'Study: System Design',
      provider: AIProvider.gemini,
      createdAt: DateTime(2025, 6, 20),
      lastUsed: DateTime.now().subtract(const Duration(days: 3)),
      personaMode: PersonaMode.studyQuiz,
      messages: [],
      totalTokens: 0,
    ),
  ];

  // ─── Suggested Prompts ──────────────────────────
  static const List<String> suggestedPrompts = [
    '💡 Explain this concept...',
    '🐛 Debug this code...',
    '📝 Write a function that...',
    '🔍 Review my code for...',
    '📊 Compare X vs Y...',
    '🎓 Teach me about...',
  ];

  // ─── Time Formatting ────────────────────────────
  static String formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${dateTime.day}/${dateTime.month}';
  }

  static String formatMessageTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}
