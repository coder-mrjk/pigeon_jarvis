// PIGEON™ — User Data Model
class PigeonUser {
  final String id;
  final String displayName;
  final String username;
  final String email;
  final String bio;
  final String aboutMe;
  final String avatarType; // "emoji" | "initials" | "color"
  final String avatarValue;
  final String bannerColor;
  final String? pronouns;
  final String? location;
  final String? website;
  final DateTime joinedAt;
  final DateTime lastSeen;
  final bool isOnline;
  final List<String> badges;
  final Map<String, String> socialLinks;
  final int profileViews;
  final List<String> followers;
  final List<String> following;
  final List<String> favorites;
  final List<String> blockedUsers;
  final bool isVerified;

  // ─── New Profile Fields ─────────────────────────────────
  final List<Map<String, String>> bioLinks;       // Up to 5 links [{title, url}]
  final List<Map<String, String>> storyHighlights; // [{name, icon}]
  final bool isPrivate;                            // Public/Private account
  final String? currentNote;                       // Instagram-style note text
  final DateTime? noteCreatedAt;                   // When the note was created
  final List<String> noteLikes;                    // User IDs who liked the current active note
  final List<String> groupIds;                     // Group IDs user belongs to (max 5)
  final List<String> communityIds;                 // Community IDs user belongs to (max 2)

  const PigeonUser({
    required this.id,
    required this.displayName,
    required this.username,
    required this.email,
    this.bio = '',
    this.aboutMe = '',
    this.avatarType = 'initials',
    this.avatarValue = '',
    this.bannerColor = '#3B8EFF',
    this.pronouns,
    this.location,
    this.website,
    required this.joinedAt,
    required this.lastSeen,
    this.isOnline = false,
    this.badges = const [],
    this.socialLinks = const {},
    this.profileViews = 0,
    this.followers = const [],
    this.following = const [],
    this.favorites = const [],
    this.blockedUsers = const [],
    this.isVerified = false,
    this.bioLinks = const [],
    this.storyHighlights = const [],
    this.isPrivate = false,
    this.currentNote,
    this.noteCreatedAt,
    this.noteLikes = const [],
    this.groupIds = const [],
    this.communityIds = const [],
  });

  int get followerCount => followers.length;
  int get followingCount => following.length;

  /// Returns true if the user has an active, non-empty note created within the last 24 hours
  bool get hasActiveNote {
    if (currentNote == null || currentNote!.isEmpty) return false;
    if (noteCreatedAt == null) return false;
    return DateTime.now().difference(noteCreatedAt!).inHours < 24;
  }

  /// Returns true if the user is currently online.
  bool get isCurrentlyOnline {
    return isOnline;
  }

  String get initials {
    final parts = displayName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
  }

  /// Check if this user is following another user
  bool isFollowing(String userId) => following.contains(userId);

  /// Check if another user is a follower
  bool isFollowedBy(String userId) => followers.contains(userId);

  factory PigeonUser.fromJson(Map<String, dynamic> json, String id) {
    return PigeonUser(
      id: id,
      displayName: json['displayName'] as String? ?? '',
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      aboutMe: json['aboutMe'] as String? ?? '',
      avatarType: json['avatarType'] as String? ?? 'initials',
      avatarValue: json['avatarValue'] as String? ?? '',
      bannerColor: json['bannerColor'] as String? ?? '#3B8EFF',
      pronouns: json['pronouns'] as String?,
      location: json['location'] as String?,
      website: json['website'] as String?,
      joinedAt: json['joinedAt'] != null 
          ? DateTime.parse(json['joinedAt'].toString()) 
          : DateTime.now(),
      lastSeen: json['lastSeen'] != null 
          ? DateTime.parse(json['lastSeen'].toString()) 
          : DateTime.now(),
      isOnline: json['isOnline'] as bool? ?? false,
      badges: (json['badges'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      socialLinks: (json['socialLinks'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, v.toString())) ?? const {},
      profileViews: json['profileViews'] as int? ?? 0,
      followers: (json['followers'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      following: (json['following'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      favorites: (json['favorites'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      blockedUsers: (json['blockedUsers'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      isVerified: json['isVerified'] as bool? ?? false,
      bioLinks: (json['bioLinks'] as List<dynamic>?)
          ?.map((e) => Map<String, String>.from(e as Map))
          .toList() ?? const [],
      storyHighlights: (json['storyHighlights'] as List<dynamic>?)
          ?.map((e) => Map<String, String>.from(e as Map))
          .toList() ?? const [],
      isPrivate: json['isPrivate'] as bool? ?? false,
      currentNote: json['currentNote'] as String?,
      noteCreatedAt: json['noteCreatedAt'] != null
          ? DateTime.parse(json['noteCreatedAt'].toString())
          : null,
      noteLikes: (json['noteLikes'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? const [],
      groupIds: (json['groupIds'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? const [],
      communityIds: (json['communityIds'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'displayName': displayName,
      'username': username,
      'email': email,
      'bio': bio,
      'aboutMe': aboutMe,
      'avatarType': avatarType,
      'avatarValue': avatarValue,
      'bannerColor': bannerColor,
      'pronouns': pronouns,
      'location': location,
      'website': website,
      'joinedAt': joinedAt.toIso8601String(),
      'lastSeen': lastSeen.toIso8601String(),
      'isOnline': isOnline,
      'badges': badges,
      'socialLinks': socialLinks,
      'profileViews': profileViews,
      'followers': followers,
      'following': following,
      'favorites': favorites,
      'blockedUsers': blockedUsers,
      'isVerified': isVerified,
      'bioLinks': bioLinks,
      'storyHighlights': storyHighlights,
      'isPrivate': isPrivate,
      'currentNote': currentNote,
      if (noteCreatedAt != null) 'noteCreatedAt': noteCreatedAt!.toIso8601String(),
      'noteLikes': noteLikes,
      'groupIds': groupIds,
      'communityIds': communityIds,
    };
  }
}
