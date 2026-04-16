# 📄 PIGEON™ — Product Requirements Document
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

## 1. Product Overview

**PIGEON™** is a fully Flutter-based, AI-first social messaging super-app. It delivers the most comprehensive text-based communication experience available — combining real-time 1:1 messaging, group chats, large-scale communities, deep JARVIS AI integration, and rich user identity/profile management.

The platform is built on **Firebase** for backend infrastructure and **Google Cloud** for AI routing, serverless logic, and scaling. AI is powered by **Google AI Studio (Gemini)** and **OpenAI GPT** models, connected via the Flutter AI Toolkit and Flutter ML Services.

This document defines every product requirement, feature specification, screen, route, data schema, logic flow, and technical standard for the PIGEON v1.0 release.

---

## 2. Goals & Objectives

### 2.1 Product Goals
- Deliver the most feature-complete text-based messaging experience on any platform
- Provide seamless, context-aware AI assistance within every conversation surface
- Build a scalable, secure, cross-platform foundation for future social features
- Establish a premium, futuristic brand identity through exceptional UI/UX

### 2.2 Non-Goals (v1 Scope Exclusions)
- Media uploads (photos, videos, files) — planned v2
- Audio / video calling — planned v4
- Stories, Reels, Feed — planned v3
- Live Streaming — planned v4
- Marketplace — planned v5

---

## 3. Essential Feature List

### 3.1 Authentication
- Firebase Auth (Google OAuth + Email/Password)
- Secure session persistence
- Guided interactive onboarding (Welcome Booklet) with premium branding visuals
- Two-factor authentication (2FA / TOTP)
- QR code login (web/desktop)
- Forced logout from all devices
- Password reset via email

### 3.2 Direct Messaging (1:1 Chats)
- Real-time text messaging via Firestore
- Delivery status: Sent / Delivered / Read (tick indicators)
- Live typing indicators
- Online / last seen status (privacy-controlled)
- Inline quoted replies (reply to specific message)
- Forward messages to any chat or group
- Emoji reactions on any message
- Pin messages inside chat
- Star / bookmark messages
- Edit sent messages (15-minute edit window)
- Delete for me / Delete for everyone
- Disappearing messages (24h / 7d / 90d)
- Scheduled messages
- Draft messages (auto-saved)
- Message threads (nested reply chains)
- Swipe-to-reply gesture
- Quick-reply pinned button
- Long-press action menu
- Bulk message selection (delete / forward / star)
- In-chat message search
- Copy message text
- Tap-to-reveal exact timestamp
- Unread message jump button
- Chat info panel
- Auto link previews for URLs
- Per-chat wallpaper and theme
- Custom chat nicknames
- Note to self (self-chat)
- Chat export as `.txt`
- Mute conversation (8h / 1 week / always)
- Archive conversation
- Block / unblock user
- Report message
- Focus / DND mode
- Message priority flagging
- AI smart reply suggestions
- Message deep permalink
- Read receipts toggle
- 10,000 character message limit

### 3.3 Message Formatting
- Bold: `*text*`
- Italic: `_text_`
- Strikethrough: `~text~`
- Inline code: `` `text` ``
- Code block: ` ```code``` `
- Spoiler (tap to reveal)
- Bullet list: `- item`
- Numbered list: `1. item`
- Block quote: `> text`

### 3.4 Groups
- Create group (name, description, members)
- Group avatar (emoji / initials / color-based)
- Group roles: Owner → Admin → Member
- Fine-grained admin permissions:
  - Who can send messages
  - Who can add/remove members
  - Who can edit group info
  - Who can pin messages
  - Who can delete messages
- Add / remove / kick / ban members
- Promote / demote members
- Transfer ownership
- Shareable group invite link (resettable)
- Join request system (approve / deny)
- Configurable max member limit (up to 1024+)
- `@everyone` and `@admins` mentions
- `@username` individual mentions
- Mention-only notification mode
- Multiple pinned messages
- Admin announcement broadcasts
- Slow mode (30s / 1min / 5min cooldown)
- Locked mode (admins-only messaging)
- Message deletion rights (configurable per role)
- Group message reactions
- Group reply threads
- Group message search
- Group info panel
- Group tags (Friends / Work / Tech / Study / Other)
- Mute group
- Archive group
- Delete group (owner only)
- Group moderation log

### 3.5 Communities
- Create community with name, description, rules, visibility (public/private)
- Sub-channels organized by category/topic
- Community announcement channel (broadcast-only)
- Community admin panel
- Community invite link
- Searchable public community directory
- Custom community roles with permission levels
- Community polls (inside any channel)
- Text-based community event posts
- Community leaderboard (top contributors by messages + reactions)
- Community moderation log
- Community reporting
- JARVIS AI as a permanent community bot member

### 3.6 JARVIS AI – Standalone
- Dedicated AI chat screen
- Multiple named conversation threads
- Thread history browser
- Rename / delete / pin threads
- AI model selector: Gemini / GPT-4o / Auto
- Streaming word-by-word response rendering
- Copy full or partial response
- Regenerate response
- Edit user message and resend
- Per-response thumbs up / down feedback
- Clear conversation / reset thread
- Full Markdown rendering (bold, italic, tables, lists, code)
- Syntax-highlighted code blocks
- "JARVIS is thinking…" animated indicator
- Token / usage stats per session
- Suggested prompt chips
- AI persona modes:
  - Casual (friendly, conversational)
  - Professional (formal, structured)
  - Creative (imaginative, expressive)
  - Debate (argues both sides)
  - Storyteller (collaborative narrative)
  - Study/Quiz (educational Q&A)
  - ELI5 (Explain Like I'm 5)
  - Writing Assistant (drafts, edits, rewrites)
- Custom system prompt (power user setting)
- Export thread as `.txt`
- Provider fallback transparency label

### 3.7 JARVIS AI – In-Chat Features
- `@JarvisAI` mention triggers inline AI in any chat or group
- Context-aware replies (reads recent message window)
- Summarize chat ("Summarize last N messages")
- Translate any message to any language
- Rephrase message (formal / casual / shorter / longer)
- Grammar + spelling fix before sending
- Explain message content
- Smart reply suggestions (3 options)
- Draft a full reply on user's behalf
- Summarize a reply thread
- JARVIS as permanent group/community bot
- `/jarvis [command]` shortcut
- AI content moderation assist
- Fact-check a claim

### 3.8 JARVIS Intelligence Engine
- Multi-turn memory per thread
- Cross-thread memory (optional, user-controlled toggle)
- User personalization (name, writing style, preferences)
- Mood detection + empathetic response adaptation
- Language auto-detection and auto-response in user's language
- Daily briefing (morning summary of notifications + reminders)
- Conversational reminder creation ("Remind me tomorrow at 9am")
- Task list management via natural language
- Note-taking ("Save this as a note — [content]")
- Knowledge Q&A
- Provider routing: Gemini primary → GPT fallback
- Provider routing logic via Cloud Functions (latency / quota / uptime checks)

### 3.9 Profiles & Identity
- Display name
- Unique `@username`
- Short bio (160 chars)
- Extended "About Me" section
- Profile avatar (emoji / initials / solid color)
- Profile banner (color gradient / solid)
- Optional pronouns field
- Optional location field (city/region)
- External website / link field
- Join date display
- Profile badges: Verified ✓, Early Adopter 🚀, Power User ⚡, AI Expert 🤖, Moderator 🛡️
- Profile views counter
- Social links (GitHub, Twitter/X, LinkedIn, etc.)

### 3.10 Privacy & Security Controls
- Profile visibility: Public / Contacts Only / Private
- Last seen: Everyone / Contacts / Nobody
- Online status: Visible / Hidden
- Read receipts: On / Off
- Who can message me: Everyone / Contacts / Nobody
- Who can add me to groups: Everyone / Contacts / Nobody
- Who can view my bio: Everyone / Contacts / Nobody
- Block list management
- Active session viewer (log out specific devices)
- Account data export (GDPR-compliant)
- Deactivate account (temporary)
- Delete account (permanent, with 30-day grace period)

### 3.11 Social Graph
- Follow system (asymmetric)
- Friend system (mutual follow = friends)
- Followers / Following count on profile
- Follow requests for private profiles
- Suggested people (AI-powered recommendations)
- Mutual connections ("N mutual friends")
- Contact discovery (username / email / QR)
- QR code profile (scannable)
- Profile share link
- User search
- Favorite / pin contacts
- Report user

### 3.12 Notifications
- Push notifications via FCM
- Per-chat notification preferences
- Per-group notification preferences
- Global notification toggle
- Mention-only mode
- Quiet hours configuration
- Notification preview (show / hide content)
- In-app notification center
- Notification history log
- Background sync

### 3.13 Settings & Customization
- Theme: Light / Dark / AMOLED
- Primary accent color picker
- Font size adjustment (Small / Medium / Large)
- Chat bubble style selector
- Language selection (i18n-ready)
- Accessibility options (high contrast, large text, reduced motion)
- Data & storage management
- Linked devices manager
- Help & support center
- Send feedback
- App version info and changelog
- Premium app branding, watermark architectures, and immersive visual assets

---

## 4. Tech Stack

### 4.1 Frontend
| Technology | Purpose |
|---|---|
| Flutter 3.x | Cross-platform UI framework |
| Dart 3.x | Programming language |
| Material Design 3 | Design system |
| GoRouter | Declarative navigation |
| Riverpod / Bloc | State management |

### 4.2 Backend
| Technology | Purpose |
|---|---|
| Firebase Auth | Authentication & session management |
| Cloud Firestore | Real-time database |
| Firebase Storage | File storage (future use) |
| Cloud Functions | Serverless business logic, AI routing |
| Firebase Cloud Messaging | Push notifications |
| Google Cloud Run | Containerized microservices |

### 4.3 AI
| Technology | Purpose |
|---|---|
| Flutter AI Toolkit | AI provider abstraction layer |
| Flutter ML Services | On-device ML capabilities |
| Google AI Studio (Gemini 1.5 Pro/Flash) | Primary AI model |
| OpenAI GPT-4 / GPT-4o | Fallback AI model |
| Cloud Functions | AI provider routing & fallback logic |

---

## 5. Screens & Routes

### Authentication
| Route | Screen |
|---|---|
| `/` | Splash Screen |
| `/login` | Login (Google + Email) |
| `/register` | Registration |
| `/forgot-password` | Password Reset |
| `/onboarding` | Profile Setup Wizard |
| `/onboarding/avatar` | Choose Avatar |
| `/onboarding/username` | Set Username |

### Main App
| Route | Screen |
|---|---|
| `/home` | Main Dashboard (chat list) |
| `/home/archived` | Archived Chats |
| `/chat/:userId` | 1:1 Direct Chat |
| `/chat/:userId/info` | Chat Info Panel |
| `/chat/:userId/search` | Search in Chat |
| `/chat/:userId/starred` | Starred Messages |
| `/chat/:userId/pinned` | Pinned Messages |
| `/chat/:userId/scheduled` | Scheduled Messages |

### Groups
| Route | Screen |
|---|---|
| `/group/new` | Create Group |
| `/group/:groupId` | Group Chat |
| `/group/:groupId/info` | Group Info |
| `/group/:groupId/settings` | Group Settings |
| `/group/:groupId/members` | Member Management |
| `/group/:groupId/permissions` | Permission Settings |
| `/group/:groupId/modlog` | Moderation Log |
| `/group/:groupId/search` | Search in Group |
| `/group/:groupId/pinned` | Pinned Messages |

### Communities
| Route | Screen |
|---|---|
| `/communities` | Community Directory |
| `/community/new` | Create Community |
| `/community/:communityId` | Community Home |
| `/community/:communityId/channel/:channelId` | Channel Chat |
| `/community/:communityId/settings` | Community Settings |
| `/community/:communityId/members` | Member Management |
| `/community/:communityId/roles` | Roles & Permissions |
| `/community/:communityId/modlog` | Moderation Log |

### AI
| Route | Screen |
|---|---|
| `/ai` | JARVIS Home (thread list) |
| `/ai/chat/:threadId` | JARVIS Conversation |
| `/ai/settings` | AI Settings & Preferences |
| `/ai/history` | Full Thread History |

### Contacts & Search
| Route | Screen |
|---|---|
| `/contacts` | Contacts List |
| `/contacts/add` | Add Contact |
| `/contacts/requests` | Follow Requests |
| `/contacts/suggestions` | Suggested People |
| `/search` | Global Search |
| `/profile/:userId` | View User Profile |

### Profile & Settings
| Route | Screen |
|---|---|
| `/profile` | My Profile |
| `/profile/edit` | Edit Profile |
| `/profile/badges` | My Badges |
| `/settings` | Settings Home |
| `/settings/notifications` | Notification Settings |
| `/settings/privacy` | Privacy Settings |
| `/settings/security` | Security (2FA, sessions) |
| `/settings/appearance` | Theme & Display |
| `/settings/accessibility` | Accessibility Options |
| `/settings/language` | Language Selection |
| `/settings/data` | Data & Storage |
| `/settings/devices` | Linked Devices |
| `/settings/account` | Account Management |
| `/settings/ai-keys` | JARVIS API Keys (Gemini + OpenAI) |
| `/settings/help` | Help & Support |
| `/settings/about` | About PIGEON |

---

## 6. Navigation Architecture

### Bottom Navigation Bar
1. 🏠 Home (Chat list)
2. 👥 Groups & Communities
3. 🤖 JARVIS AI
4. 🔍 Search
5. 👤 Profile

### Additional Navigation
- FAB (floating action button) → New Chat / New Group
- Swipe left on chat item → Archive
- Swipe right on chat item → Mark as read / Mute
- Pull-to-refresh on all list screens
- Deep linking support (`ai-pigeon.web.app/@username`, `ai-pigeon.web.app/group/:id`)

---

## 7. User Flows

### 7.1 New User Flow
1. Launch → Splash → Check auth state
2. Not authenticated → Login screen
3. New user → Registration → Onboarding wizard
4. Wizard: Set display name → Choose @username → Set bio → Pick avatar
5. Land on Home dashboard
6. Suggested contacts shown
7. Start first conversation

### 7.2 Messaging Flow
1. Home → Tap conversation or FAB → New chat
2. Search / select contact
3. Chat screen opens
4. Type message → Send
5. Real-time delivery → Ticks update
6. Long press → Action menu (react / reply / forward / star / pin / delete)
7. Swipe right → Quick reply

### 7.3 JARVIS In-Chat Flow
1. In any chat or group → Type `@JarvisAI [your question]`
2. JARVIS reads last N messages as context
3. Streaming response appears as JARVIS bubble
4. User can react, copy, or follow up

### 7.4 Community Flow
1. Discover → Community directory
2. Join public community or request access (private)
3. Browse channels
4. Post in channel
5. React, reply, mention others
6. JARVIS bot responds to `@JarvisAI` in any channel

### 7.5 Offline Flow
1. App detects no connectivity
2. Shows offline banner
3. Previously loaded messages available (Firestore cache)
4. Compose disables with "No connection" prompt
5. On reconnect → Auto-sync + pending messages sent

### 7.6 JARVIS API Key Setup Flow
1. New user → Onboarding Step 5 (optional) → Settings → AI Keys
2. User enters their Gemini API key → tap Validate
3. Cloud Function tests key with minimal request
4. If valid → key AES-256 encrypted → stored in `users/{userId}/apiKeys`
5. Key also cached in Flutter Secure Storage
6. User enters OpenAI key → same validation flow
7. User sets preferred provider (Gemini / OpenAI / Auto)
8. JARVIS is now active — all AI requests use user's own keys
9. Usage stats logged to `users/{userId}/aiUsage` per session

---

## 8. Firestore Database Schema

### `users/{userId}`
```
displayName: String
username: String            // unique @handle
email: String
bio: String                 // short bio (160 chars)
aboutMe: String             // extended about
avatarType: String          // "emoji" | "initials" | "color"
avatarValue: String         // emoji char / initials / hex color
bannerColor: String         // hex color
pronouns: String
location: String
website: String
joinedAt: Timestamp
lastSeen: Timestamp
isOnline: Boolean
badges: Array<String>
socialLinks: Map<String, String>
profileViews: Number
followers: Array<String>    // userIds
following: Array<String>    // userIds
favorites: Array<String>    // pinned contact userIds
blockedUsers: Array<String>
privacySettings: {
  profileVisibility: String   // "public" | "contacts" | "private"
  lastSeenVisibility: String
  onlineStatus: String
  readReceipts: Boolean
  whoCanMessage: String
  whoCanAddToGroup: String
  whoCanSeeBio: String
}
notificationSettings: {
  globalEnabled: Boolean
  mentionOnly: Boolean
  quietHoursStart: String
  quietHoursEnd: String
  showPreview: Boolean
}
appSettings: {
  theme: String              // "light" | "dark" | "amoled"
  accentColor: String
  fontSize: String
  language: String
  chatBubbleStyle: String
}
fcmToken: String
isVerified: Boolean
isDeactivated: Boolean
deletedAt: Timestamp
```

### `users/{userId}/apiKeys` *(subcollection — encrypted)*
```
geminiKey: String              // AES-256 encrypted Gemini API key
geminiKeyMasked: String        // last 4 chars for display only
geminiKeyStatus: String        // "active" | "invalid" | "unset"
geminiKeyValidatedAt: Timestamp
openAiKey: String              // AES-256 encrypted OpenAI API key
openAiKeyMasked: String
openAiKeyStatus: String        // "active" | "invalid" | "unset"
openAiKeyValidatedAt: Timestamp
preferredProvider: String      // "gemini" | "openai" | "auto"
```

### `users/{userId}/aiUsage`
```
geminiRequestsThisMonth: Number
openAiRequestsThisMonth: Number
totalRequestsAllTime: Number
lastSessionAt: Timestamp
monthlyResetAt: Timestamp
```

### `chats/{chatId}`
```
type: String                 // "direct" | "group"
members: Array<String>       // userIds
createdAt: Timestamp
lastMessage: String
lastMessageAt: Timestamp
lastMessageSenderId: String
pinnedMessages: Array<String>
archivedBy: Array<String>
mutedBy: Map<String, Timestamp>
customNames: Map<String, String>  // userId → custom nickname
wallpapers: Map<String, String>   // userId → wallpaper value
disappearingTimer: Number         // seconds; 0 = disabled
scheduledMessages: Array<Map>
draftMessages: Map<String, String> // userId → draft text
```

### `chats/{chatId}/messages/{messageId}`
```
senderId: String
messageType: String          // "text" | "ai" | "system"
content: String
formattedContent: Map        // parsed formatting metadata
timestamp: Timestamp
editedAt: Timestamp
isDeleted: Boolean
deletedFor: Array<String>    // "all" or specific userIds
isDeletedForEveryone: Boolean
replyToMessageId: String
forwardedFrom: String        // original chat/messageId
reactions: Map<String, Array<String>>  // emoji → [userIds]
isReadBy: Map<String, Timestamp>       // userId → readAt
isPinned: Boolean
isStarredBy: Array<String>   // userIds
mentions: Array<String>      // userIds mentioned
isAIMessage: Boolean
aiProvider: String           // "gemini" | "gpt"
priority: String             // "normal" | "urgent"
linkPreview: Map             // url, title, description, image
disappearsAt: Timestamp
scheduledFor: Timestamp
threadId: String             // if part of a reply thread
threadMessageCount: Number
```

### `groups/{groupId}`
```
groupName: String
description: String
avatarType: String
avatarValue: String
ownerId: String
admins: Array<String>
members: Array<String>
bannedMembers: Array<String>
createdAt: Timestamp
inviteLink: String
inviteLinkActive: Boolean
maxMembers: Number
tags: Array<String>
joinRequestsEnabled: Boolean
joinRequests: Array<String>  // pending userIds
slowModeSeconds: Number      // 0 = disabled
isLocked: Boolean
permissions: {
  whoCanSend: String         // "everyone" | "admins"
  whoCanAddMembers: String
  whoCanEditInfo: String
  whoCanPin: String
  whoCanDelete: String
}
pinnedMessages: Array<String>
mutedBy: Map<String, Timestamp>
lastMessage: String
lastMessageAt: Timestamp
isDeleted: Boolean
```

### `communities/{communityId}`
```
communityName: String
description: String
rules: Array<String>
ownerId: String
admins: Array<String>
moderators: Array<String>
members: Array<String>
bannedMembers: Array<String>
isPublic: Boolean
inviteLink: String
createdAt: Timestamp
categories: Array<String>
roles: Array<Map>            // custom role definitions
memberCount: Number
lastActivityAt: Timestamp
```

### `communities/{communityId}/channels/{channelId}`
```
channelName: String
description: String
category: String
isAnnouncement: Boolean       // admins-only posting
createdAt: Timestamp
createdBy: String
slowModeSeconds: Number
permissions: Map
pinnedMessages: Array<String>
lastMessage: String
lastMessageAt: Timestamp
```

### `ai_conversations/{userId}/threads/{threadId}`
```
threadName: String
provider: String             // "gemini" | "gpt" | "auto"
isPinned: Boolean
createdAt: Timestamp
lastUsed: Timestamp
messages: Array<Map>         // role, content, timestamp
systemPrompt: String
personaMode: String
contextWindow: Array<Map>
usageStats: {
  totalTokens: Number
  geminiRequests: Number
  gptRequests: Number
}
```

### `contacts/{userId}`
```
following: Array<String>
followers: Array<String>
friends: Array<String>       // mutual follows
favorites: Array<String>
invitationsSent: Array<String>
invitationsReceived: Array<String>
blockedUsers: Array<String>
suggestedContacts: Array<String>
```

### `notifications/{userId}`
```
settings: Map
logs: Array<Map>             // notification history
lastChecked: Timestamp
fcmToken: String
```

### `tasks_notes/{userId}`
```
tasks: Array<{
  id: String
  content: String
  isDone: Boolean
  createdAt: Timestamp
  dueAt: Timestamp
  createdVia: String        // "jarvis" | "manual"
}>
notes: Array<{
  id: String
  content: String
  createdAt: Timestamp
  createdVia: String
}>
reminders: Array<{
  id: String
  content: String
  remindAt: Timestamp
  isSent: Boolean
}>
```

### `moderation/{reportId}`
```
reporterId: String
reportedUserId: String
reportedMessageId: String
reportedGroupId: String
reportedCommunityId: String
reason: String
status: String               // "pending" | "reviewed" | "resolved"
createdAt: Timestamp
resolvedAt: Timestamp
resolvedBy: String
notes: String
```

---

## 9. AI Provider Switching Logic

### User-Owned API Key Model
PIGEON does **not** use a shared platform API key. Every user provides their own Gemini and OpenAI API keys via Settings → AI Keys. This gives each user full control over their AI usage, quota, and cost. Keys are AES-256 encrypted and stored in `users/{userId}/apiKeys`. All requests are proxied through Cloud Functions which retrieve the user's own keys server-side — no key is ever exposed to the client.

### Manual Mode
User selects in Settings → AI Keys:
- Google AI Studio (Gemini) → always use Gemini key only
- OpenAI (GPT-4o) → always use OpenAI key only

### Auto Mode (Default)
```
1. Cloud Function retrieves user's keys from Firestore (decrypted server-side)
2. Send request to user's Gemini key (Google AI Studio)
3. If latency > 3s → fallback to user's OpenAI key
4. If quota exceeded (429) → fallback to user's OpenAI key
5. If API error (500/503) → fallback to user's OpenAI key
6. Log provider used → stream response to client
7. Store usage stats in users/{userId}/aiUsage
```

### Key Unavailability States
```
No keys set:          → Block JARVIS, show "Set up AI Keys" CTA → /settings/ai-keys
Gemini key invalid:   → Fallback to OpenAI; warn user in AI screen
OpenAI key invalid:   → Fallback to Gemini; warn user in AI screen
Both keys invalid:    → Block JARVIS, show "Keys need attention" banner
Gemini quota hit:     → Auto-fallback to OpenAI if key available
Both quotas hit:      → Block JARVIS, show quota exhausted message with links
```

### Cloud Function Security
- All AI requests proxied through Cloud Functions (HTTPS callable)
- Firebase Auth token verified on every request
- User's keys fetched and decrypted server-side only
- Keys never logged or transmitted to client
- Per-user rate limiting (max N requests/minute) via Cloud Functions
- Abuse detection and automatic throttling

---

## 10. Security Requirements

| Requirement | Implementation |
|---|---|
| Authentication | Firebase Auth + 2FA |
| Authorization | Firestore Security Rules per collection |
| User API key storage | AES-256 encrypted in `users/{userId}/apiKeys` subcollection |
| API key access | Server-side only via Cloud Functions — never exposed to client |
| Local key cache | Flutter Secure Storage (device-level encryption) |
| Session management | Firebase session tokens + forced invalidation |
| Rate limiting | Cloud Functions middleware per user |
| Message encryption | Optional E2E (planned v2) |
| Block system | Enforced at Firestore Security Rules level |
| Report system | Stored in `moderation` collection |
| GDPR compliance | Data export + account deletion with 30-day grace period |

---

## 11. Performance Requirements

| Metric | Target |
|---|---|
| Message delivery latency | < 300ms |
| AI response time (streaming start) | < 1.5s |
| App cold start time | < 2s |
| Crash-free rate | > 99.5% |
| Cross-device sync reliability | 100% |
| Backend uptime | > 99.9% |
| Offline read availability | 100% of cached content |
| Search response time | < 500ms |

---

## 12. Versioning & Release Plan

| Version | Scope | Target |
|---|---|---|
| **PV-BETA** | Initial beta release | 01/01/2026 |
| **PV-1.0 Homing** | Core messaging, auth, profiles, social graph | 26/01/2026 |
| **PV-1.5 Jacobin** | JARVIS AI, API keys, privacy controls | 15/02/2026 |
| **PV-2.0 Tumbler** | Groups, communities foundation, notifications | 15/03/2026 |
| **PV-2.5 Fantail** | Linked devices, group roles, Glass UI overhaul | 15/04/2026 |
| **PV-3.0 Carrier** | Communities (full), media, storage | Q2 2026 |
| **PV-4.0 Pouter** | Stories, Feed, Social layer | Q3 2026 |
| **PV-5.0 Roller** | Audio/video calls, live streaming | Q4 2026 |
| **PV-6.0 Trumpeter** | Business accounts, monetization | 2027 |

---

# END OF PRD.md

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Product Requirements Document</em>
</p>
