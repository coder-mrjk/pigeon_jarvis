# 🕊️ PIGEON™
### AI-Powered Cross-Platform Messaging App built with Flutter
### © 2025–2026 Jaikarthick T. S – All Rights Reserved.

---

PIGEON™ is a next-generation, fully cross-platform **social messaging super-app** engineered from the ground up using **Flutter**. It unifies the deepest features of WhatsApp, Telegram, Instagram DMs, Facebook Messenger, and Discord into a single, cohesive, AI-first platform — powered by **Firebase**, **Google Cloud**, **Google AI Studio (Gemini)**, and **OpenAI GPT** models.

PIGEON is not just a chat app. It is an **intelligent communication ecosystem** — combining real-time 1:1 messaging, AI-powered group communities, deep **JARVIS AI** integration, and a rich user identity layer — all wrapped in a premium, futuristic Material Design 3 interface.

---

> **⚠️ Ownership Notice:**
> The PIGEON™ application is publicly deployed and usable by all end-users.
> However, the source code, infrastructure, branding, and all intellectual property are **exclusively
> owned and managed by the creator.**
> Users may use the app, but **cannot clone, copy, redistribute, modify, reverse-engineer,
> or claim ownership** of any part of this project without explicit written permission.

---

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.x-blue?logo=dart)
![Firebase](https://img.shields.io/badge/Firebase-Enabled-orange?logo=firebase)
![Platform](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-purple)
![State](https://img.shields.io/badge/State%20Management-Riverpod%20%7C%20Bloc-yellow)
![Access](https://img.shields.io/badge/Access-Private-red)
![Build](https://img.shields.io/badge/Build-Passing-brightgreen)

---

# 🚀 Feature Overview

## 🔐 Authentication & Onboarding
- Firebase Authentication (Google OAuth + Email/Password)
- Secure session persistence across devices
- Guided onboarding flow for new users
- Profile setup wizard (name, username, avatar, bio)
- Two-factor authentication (2FA)
- QR code login for web/desktop

## 💬 1:1 Direct Messaging
- Real-time text messaging via Firestore
- Message delivery status: Sent → Delivered → Read (tick system)
- Typing indicators ("typing..." shown live)
- Online / Last seen status (privacy configurable)
- Reply to specific message (inline quoted reply)
- Forward messages to any chat or group
- Emoji reactions on any message
- Pin important messages inside a chat
- Star / bookmark messages for quick access
- Edit sent messages (within 15-minute window)
- Delete for me / Delete for everyone
- Disappearing messages (24h / 7d / 90d auto-delete)
- Scheduled messages (send later)
- Draft messages (auto-saved unsent text)
- Message threads (nested reply chains)
- Swipe-to-reply gesture
- Long-press message action menu
- Select multiple messages for bulk actions (delete, forward, star)
- Message search within specific chats
- Copy message text to clipboard
- Message timestamp (tap to reveal exact time)
- Unread message jump button
- Chat info panel (shared info, pinned messages)
- Link previews auto-generated for URLs
- Per-chat wallpaper / theme customization
- Custom chat nicknames (rename contact within chat)
- Note to self (private self-chat)
- Chat export as `.txt`
- Mute conversation (8h / 1 week / always)
- Archive conversation
- Block / report user
- Focus / Do Not Disturb mode
- Message priority flag (mark as urgent)
- Smart AI replies (JARVIS-suggested responses)
- Message ID / deep permalink
- Read receipts toggle (per user)
- Large message character limit (10,000 chars)

## ✍️ Message Formatting
- **Bold** via `*text*`
- _Italic_ via `_text_`
- ~~Strikethrough~~ via `~text~`
- `Monospace / inline code` via backticks
- ` ```code blocks``` ` with syntax highlighting rendered
- Spoiler text (hidden until tapped)
- Bullet lists (`-` or `•`)
- Numbered lists (`1.`)
- Block quotes (`>`)

## 👥 Groups
- Create groups with name, description, member list
- Group avatar (emoji, initials, or color-based)
- Group roles: Owner → Admin → Member
- Fine-grained admin permissions (who can send, add, edit settings)
- Add / remove / kick / ban members
- Promote / demote members
- Transfer group ownership
- Group invite links (shareable + resettable)
- Join request system (approve / deny)
- Max member limit (configurable, up to 1024+)
- `@everyone` and `@admins` group mentions
- `@username` individual mentions
- Mention-only notifications (only notified when tagged)
- Multiple pinned messages
- Admin announcement broadcasts
- Slow mode (enforce message cooldown: 30s, 1min, 5min)
- Locked mode (admins-only messaging)
- Message deletion rights (configurable)
- Group message reactions
- Group reply threads
- Group search (search all messages in group)
- Group info panel (members, admins, pinned)
- Group tags / categories (Friends, Work, Tech, etc.)
- Mute group / archive group
- Delete group (owner only)
- Group moderation log

## 🏘️ Communities
- Create community (parent container with sub-channels)
- Community name, description, rules, and public/private toggle
- Sub-groups / channels (organized by topic/category)
- Community announcement channel (broadcast-only)
- Community admin panel (members, channels, permissions)
- Community invite link
- Community discovery (searchable public communities)
- Community roles with custom permissions
- Community polls (inside any channel)
- Community events (text-based event posts)
- Community leaderboard (top contributors)
- Community moderation log
- Report community
- JARVIS AI as a permanent community bot

## 🤖 JARVIS – AI Assistant

### 🔑 User-Owned API Key Model
PIGEON uses a **user-owned API key architecture** — each user powers JARVIS with their own personal Gemini and OpenAI API keys. This means:
- Zero AI infrastructure cost to the platform
- Users control their own AI quotas and usage
- Keys are encrypted with AES-256 before Firestore storage
- Keys are never logged, shared, or visible to anyone except the user
- All AI requests are proxied through Cloud Functions using the user's stored keys

**Setup flow:** Settings → AI Keys → Add Gemini key + Add OpenAI key → Keys validated and saved.

### Standalone AI Chat
- Dedicated full-screen JARVIS conversation interface
- Multiple named conversation threads
- Thread history browser
- Rename / delete / pin threads
- AI model selector: Gemini / GPT-4o / Auto
- Streaming word-by-word responses
- Copy full or partial AI response
- Regenerate response
- Edit last user message and re-send
- Thumbs up / down feedback per response
- Clear conversation / reset thread
- Markdown rendering inside AI responses
- Syntax-highlighted code blocks
- "JARVIS is thinking…" animated indicator
- Token / usage stats display
- Suggested prompt chips for quick start
- AI persona modes: Casual / Professional / Creative / Debate / Storyteller / Study+Quiz / ELI5 / Writing Assistant
- Custom system prompt (power user)
- Export AI conversation as `.txt`
- Provider fallback transparency (shows which model responded)

### JARVIS Inside Chats & Groups
- `@JarvisAI` mention invokes AI inline in any chat
- JARVIS responds as a message bubble in context
- Context-aware replies (reads recent message history)
- Summarize chat ("Summarize last 50 messages")
- Translate any message on demand
- Rephrase message ("Make this more formal / casual")
- Grammar + spelling correction before sending
- Explain message ("What did they mean?")
- Smart reply suggestions (3 contextual options)
- Draft reply on your behalf
- Summarize a specific reply thread
- JARVIS as a permanent group / community bot
- `/jarvis [command]` prefix shortcut
- AI moderation assist (flag inappropriate text)
- Fact-check any claim in chat

### JARVIS Intelligence Engine
- Multi-turn memory within a thread
- Cross-thread memory (optional, user-controlled)
- Personalization (name, preferences, writing style)
- Mood detection + empathetic responses
- Language auto-detection (responds in user's language)
- Daily briefing (morning summary of notifications + reminders)
- Conversational reminders ("Remind me tomorrow at 9am")
- Task list management via natural language
- Note-taking ("Save this as a note")
- Knowledge Q&A mode
- Debate mode (argues both sides)
- Collaborative storytelling mode
- Writing assistant mode
- Explain like I'm 5 mode
- Study/quiz mode

## 👤 Profiles & Identity

### Core Profile
- Display name
- Unique `@username` handle
- Short bio (160 chars)
- Extended "About Me" section
- Profile avatar (emoji, initials, or color)
- Profile banner (color gradient or solid)
- Pronouns field (optional)
- Location field (optional city/region)
- Website / external link
- Join date ("Member since...")
- Profile badges (Verified ✓, Early Adopter 🚀, Power User ⚡, etc.)
- Profile views counter
- Social links (GitHub, Twitter, LinkedIn, etc.)

### Privacy Controls
- Profile visibility: Public / Contacts Only / Private
- Last seen: Everyone / Contacts / Nobody
- Online status: Show / Hide
- Read receipts: On / Off (global toggle)
- Who can message me: Everyone / Contacts / Nobody
- Who can add me to groups: Everyone / Contacts / Nobody
- Who can view my bio: Everyone / Contacts / Nobody
- Block list management
- Active sessions viewer (log out other devices)
- Account data export
- Deactivate account (temporary)
- Delete account (permanent, with confirmation flow)

### Social Graph
- Follow system (asymmetric: follow without mutual)
- Friend system (mutual follow = friends)
- Followers / Following count on profile
- Follow requests (for private profiles)
- Suggested people (smart recommendations)
- Mutual connections display ("3 mutual friends")
- Contact discovery (by username / email / QR)
- QR code profile (scannable)
- Profile share link: `pigeon.app/@username`
- User search (by name or username)
- Favorite / pin contacts
- Report user

### Account & Settings
- Notification preferences (per chat, per group, global)
- Theme settings: Light / Dark / AMOLED
- Primary color customization
- Font size adjustment
- Chat bubble style selector
- Language selection
- Accessibility options (high contrast, large text)
- Data & storage settings
- Security settings
- Linked devices manager
- Help & support center
- Send feedback
- About PIGEON (version info, changelog)

---

# 🧱 Tech Stack

## Frontend
- Flutter 3.x (Dart)
- Material Design 3
- GoRouter (navigation)
- Riverpod / Bloc (state management)

## Backend
- Firebase Authentication
- Cloud Firestore (real-time database)
- Firebase Storage
- Cloud Functions (serverless logic)
- Firebase Cloud Messaging (FCM)
- Google Cloud Run

## AI Integration
- Flutter AI Toolkit
- Flutter ML Services
- Google AI Studio (Gemini 1.5 Pro / Flash)
- OpenAI GPT-4 / GPT-4o
- Smart provider routing via Cloud Functions

---

# 📁 Project Structure

```
pigeon_flutter/
├── android/
├── ios/
├── web/
├── linux/
├── macos/
├── windows/
├── assets/
│   ├── images/
│   ├── icons/
│   └── fonts/
├── lib/
│   ├── src/
│   │   ├── models/
│   │   ├── services/
│   │   ├── state/
│   │   ├── utils/
│   │   ├── widgets/
│   │   └── pages/
│   │       ├── auth/
│   │       ├── chat/
│   │       ├── groups/
│   │       ├── communities/
│   │       ├── ai/
│   │       └── profile/
│   ├── main.dart
│   └── app.dart
├── test/
└── pubspec.yaml
```

---

# 🗄️ Firestore Database Overview

| Collection | Purpose |
|---|---|
| `users` | Profile, settings, privacy, social graph |
| `users/{id}/apiKeys` | User's encrypted Gemini + OpenAI API keys |
| `chats` | Direct message conversations |
| `messages` | Real-time messages per chat |
| `groups` | Group metadata, roles, settings |
| `communities` | Community containers + channels |
| `ai_conversations` | JARVIS threads, history, context |
| `contacts` | Friends list, follow graph, invitations |
| `notifications` | Preferences, logs, push tokens |
| `moderation` | Reports, bans, mod logs |
| `tasks_notes` | JARVIS-created tasks and notes |

*(Full schema inside PRD.md)*

---

# ⚙️ Setup & Installation

```bash
# 1. Clone the repository
git clone https://github.com/coder-mrjk/pigeon-flutter.git
cd pigeon-flutter

# 2. Install dependencies
flutter pub get

# 3. Configure Firebase
Enable: Auth, Firestore, Storage, Messaging, Functions
Add: google-services.json (Android)
Add: GoogleService-Info.plist (iOS)

# 4. AI Keys — User-Owned Model
PIGEON does NOT use a shared platform AI key.
Each user adds their own keys inside the app:
Settings → AI Keys → Add Gemini Key + Add OpenAI Key
Keys are encrypted (AES-256) and stored in Firestore under the user's account.
Cloud Functions retrieve and use each users keys for all JARVIS requests.
No AI costs are borne by the platform. Each user's manages their own quota.

# 5. Run the app
flutter run
```

---

# 🛡️ Security

- Firebase Security Rules (strict per-collection)
- Secure token storage (Flutter Secure Storage)
- Optional end-to-end encryption (planned)
- Cloud IAM roles
- Anti-abuse rate limiting via Cloud Functions
- Block / report system
- Session management + forced logout

---

# 📲 Platform Support

| Platform | Status |
|---|---|
| Android | ✅ Supported |
| iOS | ✅ Supported |
| Web | ✅ Supported |
| Windows | ✅ Supported |
| macOS | ✅ Supported |
| Linux | ✅ Supported |

---

# ⚠️ Known Limitations

- No media sharing in current text-only build (planned in v2)
- Offline mode is read-only
- AI provider fallback may add slight response delay
- iOS notifications require APNs certificate configuration
- Web builds may require CORS adjustments for Cloud Functions
- E2E encryption is planned, not yet implemented

---

# 🔮 Roadmap

| Version | Phase | Key Features | Target |
|---|---|---|---|
| **v1 — Current** | Foundation | Full text messaging, groups, communities, JARVIS AI (user keys), profiles | 26/01/2026 |
| **v2** | Media Layer | Photo messages, voice notes, file sharing, media gallery | Q2 2026 |
| **v3** | Social Layer | Stories/Status, Reels, Feed & Posts, Discovery | Q3 2026 |
| **v4** | Live Layer | Audio/video calls, live streaming, screen share | Q4 2026 |
| **v5** | Business Layer | AI bots, subscriptions, marketplace, enterprise | 2027 |

*(Full sprint-by-sprint plan in `PLAN.md`)*

---

# 📘 Documentation

| File | Description |
|---|---|
| `README.md` | This file — product overview and setup |
| `/documentations/PRD.md` | Product Requirements Document (full feature specs + schema) |
| `/documentations/MRD.md` | Market Requirements Document (market analysis + KPIs) |
| `/documentations/PLAN.md` | MVP blueprint, sprint plan, full roadmap, API key architecture |
| `/documentations/SKILL.md` | PIGEON Glass Design System (UI/UX standards) |
| `/documentations/ABOUT.md` | Vision, mission, branding, ownership |

---

# 📜 License

This project is **not open-source.**
The application is publicly deployed and usable by all.
The source code is **private** and not licensed for redistribution, modification, cloning, or redeployment by any third party.
**All rights reserved. © 2025–2026 Jaikarthick T. S.**

---

# ❤️ Credits

Built with ❤️ using **Flutter**, **Firebase**, **Google Cloud**, **Gemini**, and **GPT** models.
Designed and engineered by **Jaikarthick T. S.**

---

# END OF README.md
