# 🗄️ PIGEON™ — Database Schema
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

## Overview

PIGEON™ uses **Cloud Firestore** (Google Firebase) as its primary database. All collections follow a strict security-first design with per-user data isolation enforced through Firebase Security Rules.

---

## Collections

### 1. `users/{userId}`
Main user profile document.

| Field | Type | Description |
|---|---|---|
| `displayName` | String | User's display name |
| `username` | String | Unique @handle |
| `email` | String | Account email |
| `bio` | String | Short bio (160 chars max) |
| `aboutMe` | String | Extended about section |
| `avatarType` | String | "emoji" \| "initials" \| "color" |
| `avatarValue` | String | Emoji char / initials / hex color |
| `bannerColor` | String | Profile banner hex color |
| `pronouns` | String | Optional pronouns |
| `location` | String | Optional city/region |
| `website` | String | External link |
| `joinedAt` | Timestamp | Account creation date |
| `lastSeen` | Timestamp | Last activity time |
| `isOnline` | Boolean | Current online status |
| `badges` | Array\<String\> | Earned badges list |
| `socialLinks` | Map\<String, String\> | Platform → URL |
| `profileViews` | Number | View counter |
| `followers` | Array\<String\> | Follower user IDs |
| `following` | Array\<String\> | Following user IDs |
| `favorites` | Array\<String\> | Pinned contact IDs |
| `blockedUsers` | Array\<String\> | Blocked user IDs |
| `isVerified` | Boolean | Verification status |
| `isPublicAccount` | Boolean | Account visibility |
| `fcmToken` | String | Push notification token |
| `privacySettings` | Map | Privacy configuration |
| `notificationSettings` | Map | Notification preferences |
| `appSettings` | Map | Theme, font size, language |

### 2. `users/{userId}/apiKeys`
Encrypted AI API keys (subcollection).

| Field | Type | Description |
|---|---|---|
| `geminiKey` | String | AES-256 encrypted Gemini key |
| `geminiKeyMasked` | String | Last 4 chars for display |
| `geminiKeyStatus` | String | "active" \| "invalid" \| "unset" |
| `geminiKeyValidatedAt` | Timestamp | Last validation time |
| `openAiKey` | String | AES-256 encrypted OpenAI key |
| `openAiKeyMasked` | String | Last 4 chars for display |
| `openAiKeyStatus` | String | "active" \| "invalid" \| "unset" |
| `openAiKeyValidatedAt` | Timestamp | Last validation time |
| `preferredProvider` | String | "gemini" \| "openai" \| "auto" |

### 3. `users/{userId}/sessions/{sessionId}`
Active device sessions for linked devices.

| Field | Type | Description |
|---|---|---|
| `deviceName` | String | Device model/name |
| `platform` | String | android \| ios \| web \| macos \| windows \| linux |
| `browser` | String | Browser name (web only) |
| `osVersion` | String | OS version string |
| `loginMethod` | String | "google" \| "email" |
| `loginTime` | Timestamp | Session start time |
| `lastActive` | Timestamp | Last activity |
| `appVersion` | String | App version |
| `isCurrentDevice` | Boolean | Current device flag |

### 4. `chats/{chatId}`
Chat metadata for 1:1 conversations.

| Field | Type | Description |
|---|---|---|
| `type` | String | "direct" \| "group" |
| `members` | Array\<String\> | Participant user IDs |
| `createdAt` | Timestamp | Chat creation time |
| `lastMessage` | String | Preview of last message |
| `lastMessageAt` | Timestamp | Time of last message |
| `lastMessageSenderId` | String | Who sent last message |
| `pinnedMessages` | Array\<String\> | Pinned message IDs |
| `mutedBy` | Map\<String, Timestamp\> | Mute settings per user |

### 5. `chats/{chatId}/messages/{messageId}`
Individual messages.

| Field | Type | Description |
|---|---|---|
| `senderId` | String | Sender user ID |
| `messageType` | String | "text" \| "ai" \| "system" |
| `content` | String | Message text |
| `timestamp` | Timestamp | Send time |
| `editedAt` | Timestamp | Last edit time |
| `isDeleted` | Boolean | Soft delete flag |
| `replyToMessageId` | String | Reply reference |
| `reactions` | Map\<String, Array\> | Emoji → user IDs |
| `isReadBy` | Map\<String, Timestamp\> | Read receipts |
| `isPinned` | Boolean | Pin status |
| `isStarredBy` | Array\<String\> | Star'd by users |
| `mentions` | Array\<String\> | @mentioned user IDs |
| `isAIMessage` | Boolean | JARVIS message flag |
| `aiProvider` | String | "gemini" \| "gpt" |

### 6. `groups/{groupId}`
Group chat metadata.

| Field | Type | Description |
|---|---|---|
| `groupName` | String | Group name |
| `description` | String | Short description |
| `avatarType` | String | Avatar style |
| `avatarValue` | String | Avatar value |
| `ownerId` | String | Creator user ID |
| `admins` | Array\<String\> | Admin user IDs |
| `members` | Array\<String\> | Member user IDs |
| `createdAt` | Timestamp | Creation time |
| `maxMembers` | Number | Member limit |
| `isLocked` | Boolean | Admin-only messaging |

### 7. `communities/{communityId}`
Community container.

| Field | Type | Description |
|---|---|---|
| `communityName` | String | Community name |
| `description` | String | Description |
| `ownerId` | String | Creator user ID |
| `admins` | Array\<String\> | Admin IDs |
| `members` | Array\<String\> | All member IDs |
| `isPublic` | Boolean | Public/private |
| `createdAt` | Timestamp | Creation time |

### 8. `ai_conversations/{userId}/threads/{threadId}`
JARVIS AI conversation threads.

| Field | Type | Description |
|---|---|---|
| `threadName` | String | Thread title |
| `provider` | String | AI model used |
| `isPinned` | Boolean | Pin status |
| `createdAt` | Timestamp | Creation time |
| `lastUsed` | Timestamp | Last activity |
| `messages` | Array\<Map\> | Conversation history |
| `personaMode` | String | Active AI persona |

### 9. `feedback/{feedbackId}` *(New in PV-2.5)*
User bug reports and feedback.

| Field | Type | Description |
|---|---|---|
| `userId` | String | Reporter's user ID |
| `displayName` | String | Reporter's name |
| `username` | String | Reporter's @handle |
| `email` | String | Reporter's email |
| `type` | String | "bug" \| "feature" \| "feedback" |
| `subject` | String | Report subject |
| `message` | String | Detailed message |
| `createdAt` | Timestamp | Submission time |
| `status` | String | "pending" \| "reviewed" \| "resolved" |

---

## Security Rules Summary

| Collection | Read | Write |
|---|---|---|
| `users/{userId}` | Public profile fields | Owner only |
| `users/{userId}/apiKeys` | Owner only | Owner only |
| `users/{userId}/sessions` | Owner only | Owner only |
| `chats/{chatId}` | Members only | Members only |
| `chats/{chatId}/messages` | Members only | Members (create), sender (edit/delete) |
| `groups/{groupId}` | Members only | Creator/Admin (settings), Members (messages) |
| `communities/{communityId}` | Members + public discovery | Creator/Admin |
| `ai_conversations/{userId}` | Owner only | Owner only |
| `feedback/{feedbackId}` | Creator only (admin) | Any authenticated user (create) |

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Database Schema</em>
</p>
