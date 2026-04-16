# 🗺️ PIGEON™ — Master Plan
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

### MVP Blueprint · Full Roadmap · Development Strategy
### © 2025–2026 Jaikarthick T. S. All Rights Reserved.

---

## 🧭 Overview

This document defines the complete development plan for PIGEON™ — from the first line of code to a full-scale social super-app. It outlines the MVP scope, phase-by-phase roadmap, sprint breakdown, architecture decisions, and milestone targets.

Every phase builds on the last. Nothing is discarded — only expanded.

---

## 🏗️ Phase 0 — Project Foundation
**Target: Pre-launch setup (Before PV-BETA)**

### 0.1 Repository & Project Setup
- [ ] Initialize Flutter 3.x project (`pigeon_flutter`)
- [ ] Configure all 6 platform targets (Android, iOS, Web, Windows, macOS, Linux)
- [ ] Set up folder architecture (`models/`, `services/`, `state/`, `widgets/`, `pages/`)
- [ ] Configure `pubspec.yaml` with all dependencies
- [ ] Set up GoRouter for navigation
- [ ] Set up Riverpod / Bloc for state management
- [ ] Configure Material Design 3 theme (Light / Dark / AMOLED)
- [ ] Set up custom font pipeline (Outfit + DM Sans + JetBrains Mono — per SKILL.md)
- [ ] Configure PIGEON Glass Design System (see SKILL.md)

### 0.2 Firebase Setup
- [ ] Create Firebase project (`pigeon-flutter`)
- [ ] Enable Firebase Authentication
- [ ] Enable Cloud Firestore
- [ ] Enable Firebase Storage
- [ ] Enable Firebase Cloud Messaging (FCM)
- [ ] Enable Cloud Functions
- [ ] Configure Firebase Security Rules (all collections)
- [ ] Add `google-services.json` (Android)
- [ ] Add `GoogleService-Info.plist` (iOS)
- [ ] Configure Firebase App Check

### 0.3 AI Key Infrastructure
- [ ] Create user API key schema in Firestore (`users/{userId}/apiKeys`)
- [ ] Implement Flutter Secure Storage for local key caching
- [ ] Build API Key Settings screen (Gemini + OpenAI input)
- [ ] Implement key validation on save (test request to each API)
- [ ] Store encrypted keys in Firestore under user's document
- [ ] Build Cloud Function AI proxy (reads user's stored keys, routes request)
- [ ] Implement key masking UI (show only last 4 chars)
- [ ] Build key deletion / rotation flow

### 0.4 Design System Foundation
- [ ] Define PIGEON Glass color tokens
- [ ] Implement glassmorphism widget library
- [ ] Build reusable components: GlassCard, GlassBubble, GlassNav, GlassButton
- [ ] Configure AMOLED dark base theme
- [ ] Set up animation constants and durations

---

## 🚀 Phase 1 — MVP (Minimum Viable Product)
**Version: PV-BETA → PV1**
**Target: 01/01/2026 (Beta) → 26/01/2026 (Stable)**

The MVP delivers a **complete, production-quality** text messaging app. Not a demo. Not a prototype. A fully functional product that real users can use daily.

### MVP Scope Definition

> **MVP Rule:** Every feature shipped in v1 must be complete, polished, and bug-free.
> Half-finished features are not shipped. Quality > quantity.

---

### 1.1 Sprint 1 — Authentication & Onboarding
**Duration: 1 week**

#### Deliverables
- Splash screen with PIGEON logo animation
- Login screen (Google OAuth + Email/Password)
- Registration screen
- Password reset flow
- Onboarding wizard:
  - Step 1: Set display name
  - Step 2: Choose `@username` (uniqueness validation)
  - Step 3: Write short bio
  - Step 4: Pick avatar (emoji / initials / color)
  - Step 5: Set up API keys (Gemini + OpenAI) — optional at onboarding, required before first JARVIS use
- Two-factor authentication (2FA / TOTP) setup
- Secure session persistence

#### Screens
`/` → `/login` → `/register` → `/forgot-password` → `/onboarding`

---

### 1.2 Sprint 2 — Core Messaging Engine
**Duration: 2 weeks**

#### Deliverables
- Real-time Firestore message listener
- Send / receive text messages
- Message delivery tick system (Sent → Delivered → Read)
- Typing indicators
- Online / last seen status
- Message formatting engine (Bold, Italic, Strikethrough, Code, Quote, Lists, Spoiler)
- Link preview auto-generation
- Long-press message action menu (React / Reply / Forward / Star / Pin / Copy / Delete)
- Swipe-to-reply gesture
- Emoji reactions on messages
- Reply to specific message (quoted inline)
- Pin messages
- Star / bookmark messages
- Edit sent messages (15-min window)
- Delete for me / Delete for everyone
- Bulk message selection
- Message search within chat
- Unread message jump button
- Chat info panel
- Per-chat wallpaper and theme
- Custom chat nicknames
- Mute / Archive / Block / Report

#### Screens
`/home` → `/chat/:userId` → `/chat/:userId/info` → `/chat/:userId/search`

---

### 1.3 Sprint 3 — Advanced Messaging Features
**Duration: 1 week**

#### Deliverables
- Disappearing messages (24h / 7d / 90d)
- Scheduled messages
- Draft messages (auto-save)
- Message threads (nested reply chains)
- Note to self (self-chat)
- Chat export as `.txt`
- Focus / DND mode
- Message priority flagging
- Message deep permalink
- Read receipts toggle

---

### 1.4 Sprint 4 — Groups
**Duration: 2 weeks**

#### Deliverables
- Create group (name, description, avatar, members)
- Group roles: Owner → Admin → Member
- Fine-grained permission system
- Add / remove / kick / ban / promote / demote members
- Transfer ownership
- Shareable invite link (resettable)
- Join request system
- `@everyone`, `@admins`, `@username` mentions
- Mention-only notifications
- Multiple pinned messages
- Admin announcements
- Slow mode
- Locked mode
- Group message reactions + threads
- Group message search
- Group tags / categories
- Moderation log
- All chat features (edit, delete, star, pin, react, reply, forward) within groups

#### Screens
`/group/new` → `/group/:id` → `/group/:id/info` → `/group/:id/settings` → `/group/:id/members` → `/group/:id/permissions` → `/group/:id/modlog`

---

### 1.5 Sprint 5 — Communities
**Duration: 1.5 weeks**

#### Deliverables
- Create community (name, description, rules, visibility)
- Sub-channels (organized by category)
- Announcement channel (broadcast-only)
- Community invite link
- Public community directory
- Custom roles + permissions
- Community polls
- Text-based event posts
- Community leaderboard
- Moderation log
- Community reporting
- JARVIS AI as community bot

#### Screens
`/communities` → `/community/new` → `/community/:id` → `/community/:id/channel/:channelId` → `/community/:id/settings` → `/community/:id/members` → `/community/:id/roles`

---

### 1.6 Sprint 6 — JARVIS AI (User API Keys)
**Duration: 2 weeks**

#### API Key Architecture
```
Flow:
1. User adds their Gemini API key in Settings → AI Keys
2. User adds their OpenAI API key in Settings → AI Keys
3. Keys validated via test request before saving
4. Keys encrypted and stored in Firestore: users/{userId}/apiKeys
5. Keys also cached locally in Flutter Secure Storage
6. All JARVIS requests route through Cloud Function
7. Cloud Function retrieves user's keys from Firestore
8. Cloud Function calls Gemini first, GPT as fallback
9. Response streamed back to client
10. Usage stats logged per user
```

#### Deliverables
- API Key Settings screen:
  - Gemini API key input (masked, validated)
  - OpenAI API key input (masked, validated)
  - Key status indicators (✅ Active / ❌ Invalid / ⚠️ Not Set)
  - "Get your Gemini key" deep link → aistudio.google.com
  - "Get your OpenAI key" deep link → platform.openai.com
  - Key deletion flow
  - Key rotation (replace with new key)
  - Last validated timestamp
- Dedicated JARVIS AI screen (thread list)
- JARVIS conversation screen (streaming responses)
- Thread management (create / rename / pin / delete)
- AI model selector (Gemini / GPT / Auto)
- AI persona modes (8 modes)
- Custom system prompt
- Suggested prompt chips
- Markdown + code rendering
- Token usage display
- `@JarvisAI` in-chat mentions
- Smart reply suggestions
- Summarize / Translate / Rephrase / Explain / Fact-check
- JARVIS reminders + tasks + notes
- Daily briefing
- Export thread

#### Screens
`/ai` → `/ai/chat/:threadId` → `/ai/settings` → `/ai/history` → `/settings/ai-keys`

---

### 1.7 Sprint 7 — Profiles & Identity
**Duration: 1 week**

#### Deliverables
- Full profile screen (all fields)
- Edit profile screen
- Profile badges system
- Profile views counter
- Follow / friend system
- Followers / Following lists
- Follow requests (private profiles)
- Suggested people
- Contact discovery (username / email / QR)
- QR code profile
- Report user
- All privacy controls
- Active sessions viewer
- Account data export
- Deactivate / Delete account

#### Screens
`/profile` → `/profile/edit` → `/profile/:userId` → `/contacts` → `/contacts/add` → `/contacts/requests` → `/contacts/suggestions`

---

### 1.8 Sprint 8 — Search, Notifications & Settings
**Duration: 1 week**

#### Deliverables
- Global search (chats, groups, communities, users, messages)
- In-app notification center
- FCM push notification integration
- Per-chat / per-group notification preferences
- Quiet hours
- Theme settings (Light / Dark / AMOLED)
- Accent color picker
- Font size adjustment
- Chat bubble style selector
- Language selection
- Accessibility options
- Linked devices manager
- Help & support
- About PIGEON (version, changelog)

#### Screens
`/search` → `/settings` (all sub-routes) → `/settings/notifications` → `/settings/privacy` → `/settings/security` → `/settings/appearance` → `/settings/ai-keys`

---

### 1.9 Sprint 9 — QA, Polish & Launch
**Duration: 1 week**

#### Deliverables
- Full regression testing across all 6 platforms
- Performance profiling (startup time, scroll FPS, message latency)
- Firestore Security Rules audit
- Edge case handling (empty states, error states, offline states)
- Animation polish pass
- Accessibility review
- App store screenshots and listing
- Beta release (PV-BETA) → 01/01/2026
- Bug fix sprint
- Stable release (PV1) → 26/01/2026

---

## 📊 MVP Feature Count

| Domain | Features |
|---|---|
| Authentication & Onboarding | 12 |
| 1:1 Direct Messaging | 45 |
| Message Formatting | 9 |
| Groups | 32 |
| Communities | 18 |
| JARVIS AI (User Keys) | 38 |
| Profiles & Identity | 28 |
| Search & Notifications | 14 |
| Settings & Customization | 18 |
| **TOTAL MVP** | **~215 features** |

---

## 🗺️ Full Product Roadmap

---

### 📦 v1 — Foundation (Current)
**26/01/2026 — Indian Republic Day Launch**

The complete text-based social messaging platform. Everything in the MVP above.

**Theme:** *"The smartest messenger ever built."*

---

### 📦 v2 — Media Layer
**Target: Q2 2026**

> Extend every surface with rich media — keeping AI integration throughout.

#### New Features
- Photo messages (in-chat image sharing)
- Voice note recording + playback
- File sharing (documents, PDFs)
- Per-chat media gallery
- Image viewer with zoom/swipe
- Voice message waveform visualization
- Audio message speed control (1x / 1.5x / 2x)
- File preview (in-app document viewer)
- Media compression settings
- Auto-download preferences (Wi-Fi / cellular / never)
- JARVIS image description ("What's in this image?")
- JARVIS voice transcription (voice note → text)
- Sticker packs
- GIF search and sending
- Animated emoji reactions

---

### 📦 v3 — Social Layer
**Target: Q3 2026**

> Transform PIGEON from a messenger into a full social platform.

#### New Features
**Stories & Status**
- 24-hour text status (colored backgrounds, formatted text)
- Story viewer with seen receipts
- Mute stories from specific users
- Reply to story (opens DM)
- Story reactions
- Close Friends list for stories

**Feed & Posts**
- Scrollable post feed (following-based)
- Create text posts (formatted, rich text)
- Post reactions + comments
- Share post to chat / group
- Save / bookmark posts
- Trending posts discovery
- Hashtag system
- JARVIS-generated post suggestions
- Post scheduling

**Reels & Short Video**
- Short-form video feed (For You Page)
- Record and upload reels
- Reel captions + hashtags
- Reel reactions + comments + shares
- JARVIS reel caption generator
- Reel discovery algorithm

---

### 📦 v4 — Live Layer
**Target: Q4 2026**

> Real-time audio, video, and live streaming.

#### New Features
- 1:1 audio calls (WebRTC)
- 1:1 video calls
- Group audio calls (up to 32 participants)
- Group video calls
- Screen sharing
- Call recording (with consent prompt)
- Live streaming (broadcast to followers / community)
- Live reactions and comments
- Live co-hosting
- Scheduled live events
- Noise cancellation
- Background blur / replacement

---

### 📦 v5 — Business Layer
**Target: 2027**

> Monetization, enterprise, and ecosystem expansion.

#### New Features
- Business accounts (verified profiles, contact buttons)
- AI-powered chatbots (custom JARVIS bots per community)
- PIGEON Subscriptions (premium AI features, themes, badges)
- AI credits system
- Marketplace (buy/sell listings with text + photo)
- Enterprise messaging (team workspaces)
- Admin analytics dashboard
- Custom community domains
- API access for developers
- PIGEON for Teams (B2B tier)
- White-label licensing

---

## 🔑 JARVIS API Key Model — Detailed Architecture

### Why User-Owned Keys?
PIGEON does not proxy AI through a shared platform key. Every user brings their own Gemini and OpenAI API keys. This means:
- **Zero AI infrastructure cost** for PIGEON
- **User-controlled AI usage** — they manage their own quotas
- **Privacy-first** — keys belong to the user, not the platform
- **Scalable by design** — no central quota bottleneck
- **Full model access** — users get the full capability of their chosen tier

### Key Storage Architecture
```
Firestore: users/{userId}
  └── apiKeys (encrypted subcollection)
        ├── geminiKey: String (AES-256 encrypted)
        ├── geminiKeyMasked: String (last 4 chars for display)
        ├── geminiKeyStatus: String ("active" | "invalid" | "unset")
        ├── geminiKeyValidatedAt: Timestamp
        ├── openAiKey: String (AES-256 encrypted)
        ├── openAiKeyMasked: String
        ├── openAiKeyStatus: String
        ├── openAiKeyValidatedAt: Timestamp
        └── preferredProvider: String ("gemini" | "openai" | "auto")

Local Cache:
  Flutter Secure Storage:
    ├── pigeon_gemini_key → encrypted key
    └── pigeon_openai_key → encrypted key
```

### AI Request Flow
```
User sends message / @JarvisAI mention
        ↓
Client sends request to Cloud Function (no key in request)
        ↓
Cloud Function authenticates user (Firebase Auth token)
        ↓
Cloud Function fetches user's keys from Firestore
        ↓
Decrypts key server-side
        ↓
If preferredProvider == "gemini" OR "auto":
    → Call Gemini API with user's Gemini key
    → If error / quota / timeout → fallback to OpenAI
If preferredProvider == "openai":
    → Call OpenAI API directly with user's OpenAI key
        ↓
Stream response back to client
        ↓
Log usage stats to users/{userId}/aiUsage
```

### API Key Settings Screen Spec
```
Screen: /settings/ai-keys

Sections:
  1. JARVIS AI Keys
     Header: "Your API keys power JARVIS. They are encrypted
              and stored securely. Only you can use them."

  2. Google Gemini API Key
     - Input field (password-type, masked)
     - Status badge: ✅ Active / ❌ Invalid / ⚠️ Not Set
     - Last validated: [timestamp]
     - [Validate Key] button → test request
     - [Delete Key] button (with confirmation)
     - Help text: "Get your free key at aistudio.google.com"
     - Deep link button → opens Google AI Studio

  3. OpenAI API Key
     - Same structure as above
     - Help text: "Get your key at platform.openai.com"
     - Deep link button → opens OpenAI platform

  4. Preferred Provider
     - Segmented control: Gemini / OpenAI / Auto
     - Auto description: "JARVIS will try Gemini first,
                          then fall back to OpenAI if needed."

  5. Usage Stats
     - Gemini requests this month: [N]
     - OpenAI requests this month: [N]
     - Last JARVIS session: [timestamp]

  6. Security Note
     - "Your API keys are encrypted with AES-256 before storage.
        They are never logged, shared, or used by anyone except you."
```

### Key Validation Logic
```dart
// On "Validate Key" tap:
Future<bool> validateGeminiKey(String key) async {
  // Send minimal test request to Gemini
  // e.g., "Say hello" with max_tokens: 5
  // If 200 response → key valid → save to Firestore + Secure Storage
  // If 401/403 → invalid key → show error
  // If 429 → quota exceeded → warn user
}
```

### JARVIS Unavailability States
```
No keys set:
  → Show "Set up JARVIS" prompt in AI screen
  → CTA button → /settings/ai-keys

Both keys invalid:
  → Show "Your API keys need attention" banner
  → CTA → /settings/ai-keys

Gemini quota exceeded, no OpenAI key:
  → "Gemini quota reached. Add an OpenAI key as backup."

Both keys set, both exhausted:
  → "Both your API quotas are exhausted. Check your usage on
      Google AI Studio and OpenAI platform."
```

---

## 📅 Timeline Summary

| Milestone | Target Date |
|---|---|
| Phase 0 — Project Foundation | December 2025 |
| Sprint 1 — Auth & Onboarding | Week 1, January 2026 |
| Sprint 2 — Core Messaging | Weeks 2–3, January 2026 |
| Sprint 3 — Advanced Messaging | Week 3, January 2026 |
| Sprint 4 — Groups | Weeks 3–4, January 2026 |
| Sprint 5 — Communities | Week 4, January 2026 |
| Sprint 6 — JARVIS AI | Weeks 4–5, January 2026 |
| Sprint 7 — Profiles | Week 5, January 2026 |
| Sprint 8 — Search & Settings | Week 5, January 2026 |
| Sprint 9 — QA & Polish | Week 6, January 2026 |
| **PV-BETA Launch** | **01/01/2026** |
| **PV1 Stable Launch** | **26/01/2026** |
| **v2 — Media Layer** | **Q2 2026** |
| **v3 — Social Layer** | **Q3 2026** |
| **v4 — Live Layer** | **Q4 2026** |
| **v5 — Business Layer** | **2027** |

---

## ✅ Definition of Done (DoD)

A feature is "done" when:
1. ✅ Fully implemented across all targeted platforms
2. ✅ Unit tested (logic layer)
3. ✅ Widget tested (UI layer)
4. ✅ Firestore Security Rules updated for any new collection
5. ✅ Empty state handled (no data)
6. ✅ Error state handled (network failure, API error)
7. ✅ Offline state handled (graceful degradation)
8. ✅ Accessibility checked (screen reader, font scale)
9. ✅ Animation reviewed (60fps on mid-range device)
10. ✅ Design reviewed against PIGEON Glass Design System

---

# END OF PLAN.md

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Master Plan</em>
</p>
