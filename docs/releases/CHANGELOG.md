# 📝 PIGEON™ — Changelog
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

### Complete Version History
### © 2025–2026 Jaikarthick T. S. All Rights Reserved.

> All notable changes to PIGEON™ are documented in this file.
> Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
> Versioning follows the **Pigeon Versioning (PV)** system — see [VERSIONING.md](VERSIONING.md).

---

## [PV-2.5] Fantail — 2026-04-15 ✅ Current Release

### 🎯 Theme: *"Polished, Secure & Organized"*

### Added
- **Linked Devices System** — Full multi-device session management
  - View all active sessions with device name, platform, and browser info
  - Remote logout (kick) any device from the Linked Devices screen
  - "This Device" badge on current session
  - Real-time session updates
  - Automatic session cleanup on logout
- **Group Role System Enhancements**
  - Creator gatekeeper for nested community groups
  - Admin join request workflow with Creator approval
  - Member request-to-join system with notification flow
  - Role-based permission enforcement across all group surfaces
- **Welcome Booklet** — 6-page interactive onboarding for first-time users
  - Feature showcase pages with animated illustrations
  - JARVIS AI introduction with BYOK explanation
  - Privacy & Security overview with legal links
  - Design system showcase with color palette
  - Get Started page with setup steps
  - SharedPreferences flag — shows only on first launch
- **Bug Report / Feedback System** — Production-grade triple-save
  - In-app form with type selector (Bug / Feature / Feedback / Other)
  - Auto-collected user info (UID, username, email, device, platform)
  - Saves to Firestore `feedback` collection
  - Saves to Google Sheets via Apps Script
  - Sends in-app notification to developer's PIGEON account
  - Success view with confirmation badges
- **In-App Legal Screens**
  - Comprehensive Privacy Policy (11 sections)
  - Comprehensive Terms of Service (14 sections)
  - Accessible from Profile, Login, and Welcome Booklet
- **In-App User Guide** — Expandable section guide
  - Quick Start, Messaging, AI, Groups, Profile, Privacy, Themes, Pro Tips
- **Coming Soon Placeholders** — Development dialog for features under construction
  - Communities → "Coming Soon" dialog
  - Storage → "Coming Soon" dialog
- **PIGEON Glass Design System Overhaul**
  - Complete UI/UX redesign with glassmorphism throughout
  - Aurora gradient banner on profile (blue→violet→pink flowing gradient)
  - Instagram-style gradient ring on avatars with active notes
  - Shimmer animation on search bar placeholder
  - Bouncy spring animation on navigation bar tab switches
  - Gradient-filled filter chips with glow shadows
  - Gradient compose FAB with ambient blue glow
  - Animated stat counters with bounce-scale entrance
  - Enhanced light/dark/AMOLED theme support
  - Spring-physics animations across all screens
  - Premium navigation bar with deep glass blur (40 sigma)
- **Industrial-Grade Documentation** — 30 professional documents
  - SRS (IEEE 830 compliant), SDD, Testing Plan, Deployment Guide
  - Product, engineering, strategy, legal, branding
  - Full changelog, release notes, versioning strategy
  - Privacy policy, terms of service, copyright notices
  - Brand guidelines with integrated press kit
- **Project Restructuring**
  - Professional folder organization (docs/, branding/, assets/)
  - Complete developer documentation
  - Brand assets consolidation

### Changed
- Updated all documentation to PV-2.5 version references
- Improved notification system with inbox count badges
- Enhanced group information screen with role indicators
- Refined profile screen layout and privacy controls

### Fixed
- Online/offline status indicator accuracy
- Group member count synchronization
- Notification delivery for both public and private accounts
- Avatar display in highlight sections
- Browser-specific notification handling (Chrome)

---

## [PV-2.0] Tumbler — 2026-03-15

### 🎯 Theme: *"Groups & Community Foundation"*

### Added
- **Group Chat System** — Full multi-user group messaging
  - Create groups with name, description, and avatar
  - Creator / Admin / Member role hierarchy
  - Add/remove/kick members with role-based permissions
  - Group invitation system via inbox notifications
  - Maximum 10 members per group, 5 groups per user
  - Group info screen with member list and role badges
  - Leave group functionality with count management
- **Community Foundation** — Core community architecture
  - Community creation wizard (name, description, avatar, members)
  - Automatic "General" group creation within communities
  - Maximum 15 members, 5 nested groups per community
  - Community member list with role management
  - Public/private community visibility setting
  - Nested group creation with member selection from community pool
- **Group Chat Features**
  - Real-time messaging within groups
  - @mention system (@username tagging)
  - Emoji support in group messages
  - Join/leave system messages
  - Group message deletion
- **Advanced Notification System**
  - Inbox screen with notification categories
  - Group invitation notifications
  - Community invitation notifications
  - Join request notifications for creators/admins

### Changed
- Enhanced bottom navigation with Groups tab
- Improved FAB button with Create Group / Create Community options
- Updated search to include group and community discovery

---

## [PV-1.5] Jacobin — 2026-02-15

### 🎯 Theme: *"Intelligence & Identity"*

### Added
- **JARVIS AI Integration** — Full AI assistant system
  - Dedicated JARVIS AI home screen with conversation threads
  - Thread management (create, rename, delete, pin)
  - AI model selector: Gemini / GPT-4o / Auto
  - Streaming word-by-word response rendering
  - 8 AI persona modes (Casual, Professional, Creative, Debate, Storyteller, Study/Quiz, ELI5, Writing Assistant)
  - Markdown rendering in AI responses with syntax-highlighted code blocks
  - "JARVIS is thinking…" animated indicator
  - Suggested prompt chips for quick start
  - Copy, regenerate, and feedback (thumbs up/down) per response
- **API Key Management**
  - Settings → AI Keys screen for Gemini & OpenAI key management
  - Key validation with test request before saving
  - AES-256 encryption for stored keys
  - Key status indicators (Active / Invalid / Not Set)
  - Key masking (show only last 4 characters)
  - Deep links to Google AI Studio and OpenAI Platform
- **JARVIS In-Chat** — AI within conversations
  - `@JarvisAI` mention triggers inline AI responses
  - Context-aware replies reading recent message history
  - Smart reply suggestions
- **Advanced Profile Features**
  - Extended "About Me" section
  - Profile badges system (Verified, Early Adopter, Power User)
  - Profile views counter
  - Social links (GitHub, Twitter, LinkedIn)
  - QR code profile sharing
- **Privacy Controls**
  - Profile visibility: Public / Contacts Only / Private
  - Last seen visibility settings
  - Online status toggle
  - Read receipts toggle
  - Who can message me settings
  - Block list management

### Changed
- Improved chat screen with AI reply integration
- Enhanced profile screen with full social features
- Updated settings with AI Keys section

---

## [PV-1.0] Homing — 2026-01-26 (Republic Day 🇮🇳)

### 🎯 Theme: *"The Foundation"*

### Added
- **Authentication System**
  - Firebase Authentication with Google OAuth
  - Email/Password registration and login
  - Secure session persistence across devices
  - Password reset via email
  - Guided onboarding flow for new users
  - Profile setup wizard (name, username, avatar, bio)
- **Core 1:1 Messaging**
  - Real-time text messaging via Cloud Firestore
  - Message delivery status: Sent → Delivered → Read (tick system)
  - Live typing indicators ("typing..." shown in real-time)
  - Online / Last seen status display
  - Reply to specific message (inline quoted reply)
  - Emoji reactions on any message
  - Pin important messages inside a chat
  - Star / bookmark messages for quick access
  - Edit sent messages (within 15-minute window)
  - Delete for me / Delete for everyone
  - Message search within specific chats
  - Copy message text to clipboard
  - Unread message jump button
  - Chat info panel
- **Message Formatting**
  - **Bold** via `*text*`
  - _Italic_ via `_text_`
  - ~~Strikethrough~~ via `~text~`
  - `Monospace` via backticks
  - Code blocks with syntax highlighting
  - Block quotes
- **User Profiles**
  - Display name and unique @username
  - Short bio (160 characters)
  - Profile avatar (emoji, initials, or color-based)
  - Profile banner (color gradient)
  - Join date display
- **Social Graph**
  - Follow system (asymmetric following)
  - Friend system (mutual follow = friends)
  - Followers / Following count
  - Follow requests for private profiles
  - User search by name or username
  - Contact discovery
- **Notifications**
  - Push notifications via Firebase Cloud Messaging
  - In-app notification center
  - Follow request notifications
  - Message notifications
- **Settings**
  - Theme settings: Light / Dark / AMOLED
  - Account management
  - About PIGEON screen
- **PIGEON Glass Design System**
  - Glassmorphism-based UI throughout
  - Material Design 3 foundation
  - Custom glass components library
  - AMOLED-optimized dark theme

### Technical Foundation
- Flutter 3.x cross-platform framework
- GoRouter declarative navigation
- Riverpod state management
- Cloud Firestore real-time database
- Firebase Cloud Messaging for push notifications
- 6-platform support (Android, iOS, Web, macOS, Windows, Linux)

---

## [PV-BETA] — 2026-01-01

### 🎯 Theme: *"First Light"*

### Added
- Initial beta release for testing
- Basic authentication (Google Sign-In)
- Simple messaging prototype
- Splash screen with PIGEON logo animation
- Material Design 3 theme foundation
- Basic navigation structure

### Known Issues (Resolved in PV-1.0)
- Limited message formatting
- No notification system
- Basic UI without Glass Design System
- Single-platform testing only

---

## Version Summary

> Each PIGEON™ version is named after a real pigeon breed — honoring the carrier pigeons that inspired our name.

| Version | Breed Name | Release Date | Features Added | Status |
|---|---|---|---|---|
| PV-BETA | — | 2026-01-01 | ~10 | ✅ Superseded |
| PV-1.0 | Homing | 2026-01-26 | ~85 | ✅ Superseded |
| PV-1.5 | Jacobin | 2026-02-15 | ~45 | ✅ Superseded |
| PV-2.0 | Tumbler | 2026-03-15 | ~40 | ✅ Superseded |
| **PV-2.5** | **Fantail** | **2026-04-15** | **~35** | **✅ Current** |
| PV-3.0 | Carrier | Q2 2026 | ~30 | 🚧 In Development |
| PV-4.0 | Pouter | Q3 2026 | ~25 | 📋 Planned |
| PV-5.0 | Roller | Q4 2026 | ~20 | 📋 Planned |
| PV-6.0 | Trumpeter | 2027 | ~25 | 📋 Planned |

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Changelog</em>
</p>
