<p align="center">
  <img src="assets/images/pigeon_logo.png" alt="PIGEON™ Logo" width="180"/>
</p>

<h1 align="center">🕊️ PIGEON™</h1>
<h3 align="center">The World's First AI-Powered Social Messaging Super-App</h3>

<p align="center"><strong>PV-3.0 is a ground-up rebuild.</strong> For what the app does now and how to run it, read <a href="docs/SETUP.md">docs/SETUP.md</a>. The details below describe PV-2.5.</p>
<p align="center"><em>Built with pride in India 🇮🇳 by Jaikarthick T. S. | KarthiX Labs</em></p>

<p align="center">
  <img src="https://img.shields.io/badge/Version-PV--2.5-00D4AA?style=for-the-badge&logo=data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI+PHBhdGggZD0iTTEyIDJMNCAyMGgyMEwxMiAyeiIgZmlsbD0id2hpdGUiLz48L3N2Zz4=" alt="Version"/>
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart" alt="Dart"/>
  <img src="https://img.shields.io/badge/Firebase-Enabled-FFCA28?style=for-the-badge&logo=firebase" alt="Firebase"/>
  <img src="https://img.shields.io/badge/Gemini_AI-Integrated-8E75B2?style=for-the-badge&logo=google" alt="Gemini"/>
  <img src="https://img.shields.io/badge/Made_in-India_🇮🇳-FF9933?style=for-the-badge" alt="Made in India"/>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platforms-Android_·_iOS_·_Web_·_macOS_·_Windows_·_Linux-7C4DFF?style=flat-square" alt="Platforms"/>
  <img src="https://img.shields.io/badge/License-Proprietary-E53935?style=flat-square" alt="License"/>
  <img src="https://img.shields.io/badge/Build-Passing-4CAF50?style=flat-square" alt="Build"/>
  <img src="https://img.shields.io/badge/Status-Active_Development-2196F3?style=flat-square" alt="Status"/>
</p>

---

> *"The world's most intelligent social messenger — AI-first, glass-beautiful, user-powered."*

**PIGEON™** is a next-generation, fully cross-platform **social messaging super-app** engineered from the ground up using **Flutter**. It unifies the deepest features of WhatsApp, Telegram, Instagram DMs, Facebook Messenger, and Discord into a single, cohesive, AI-first platform — powered by **Firebase**, **Google Cloud**, **Google AI Studio (Gemini)**, and **OpenAI GPT** models.

PIGEON is not just a chat app. It is an **intelligent communication ecosystem** — combining real-time 1:1 messaging, AI-powered group communities, deep **JARVIS AI** integration, and a rich user identity layer — all wrapped in a premium, futuristic **PIGEON Glass** design system.

---

## ⚠️ Ownership & Intellectual Property

> **PIGEON™** is publicly deployed and usable by all end-users.
> The source code, infrastructure, branding, and all intellectual property are **exclusively owned and managed by the creator.**
> Users may use the app, but **cannot clone, copy, redistribute, modify, reverse-engineer, or claim ownership** of any part of this project without explicit written permission.
>
> **© 2025–2026 Jaikarthick T. S. All Rights Reserved.**

---

## 🚀 Feature Highlights

<table>
<tr>
<td width="50%">

### 💬 Real-Time Messaging
- Instant 1:1 text messaging via Firestore
- Delivery status: Sent → Delivered → Read
- Typing indicators & online status
- Message reactions, replies, starring, pinning
- Edit, delete, forward, schedule messages
- Rich text formatting & link previews

</td>
<td width="50%">

### 🤖 JARVIS AI Assistant
- Embedded AI in every chat, group & community
- Invoke with `@JarvisAI` mid-conversation
- 8 persona modes (Casual, Professional, Creative…)
- Powered by **your own** Gemini & OpenAI API keys
- Context-aware, multi-turn conversations
- Smart replies, translations, summaries

</td>
</tr>
<tr>
<td>

### 👥 Groups & Communities
- Groups with Creator/Admin/Member roles
- Communities with nested sub-groups
- Join request & invitation systems
- @mentions and role-based permissions
- Moderation tools & system messages

</td>
<td>

### 🔒 Privacy & Security
- Configurable profile visibility
- Linked devices with remote logout
- AES-256 encrypted API key storage
- Follow/friend system with request workflow
- Block, report & moderation tools

</td>
</tr>
<tr>
<td>

### 🎨 PIGEON Glass & Premium Branding
- Apple Tahoe-inspired glassmorphism UI
- Fully integrated brand visuals, immersive hero banners, and logos
- Interactive Welcome Booklet for interactive onboarding
- Light · Dark · True AMOLED themes
- 60fps spring-physics animations
- Premium, futuristic Material Design 3

</td>
<td>

### 🌍 Cross-Platform
- Android · iOS · Web · macOS · Windows · Linux
- Single Flutter codebase → 6 platforms
- Consistent premium experience everywhere
- Deep linking support

</td>
</tr>
</table>

---

## 🧱 Tech Stack

| Layer | Technology | Purpose |
|---|---|---|
| **Frontend** | Flutter 3.x / Dart 3.x | Cross-platform UI framework |
| **Design** | Material Design 3 + PIGEON Glass | Premium glassmorphism design system |
| **Navigation** | GoRouter | Declarative routing & deep links |
| **State** | Flutter Riverpod | Reactive state management |
| **Auth** | Firebase Authentication | Google OAuth + Email/Password |
| **Database** | Cloud Firestore | Real-time NoSQL database |
| **Messaging** | Firebase Cloud Messaging | Push notifications |
| **AI (Primary)** | Google AI Studio (Gemini) | Primary AI model (user-owned keys) |
| **AI (Fallback)** | OpenAI GPT-4o | Fallback AI model (user-owned keys) |
| **Functions** | Cloud Functions | Serverless AI routing & logic |

---

## 📲 Platform Support

| Platform | Status | Notes |
|---|---|---|
| Android | ✅ Supported | APK & Play Store ready |
| iOS | ✅ Supported | App Store ready |
| Web | ✅ Supported | Progressive Web App |
| macOS | ✅ Supported | Native desktop app |
| Windows | ✅ Supported | Native desktop app |
| Linux | ✅ Supported | Native desktop app |

---

## ⚙️ Quick Start

```bash
# 1. Clone the repository
git clone https://github.com/coder-mrjk/pigeon_jarvis.git
cd pigeon_jarvis

# 2. Install dependencies
flutter pub get

# 3. Configure Firebase
# Enable: Auth, Firestore, Storage, Messaging, Functions
# Add: google-services.json (Android)
# Add: GoogleService-Info.plist (iOS)

# 4. Run the app
flutter run

# 5. AI Setup (In-App)
# Settings → AI Keys → Add your Gemini & OpenAI keys
# Keys are AES-256 encrypted — only you can use them
```

> 📖 For deployment instructions, see [Deployment Guide](docs/engineering/DEPLOYMENT.md)

---

## 📚 Documentation

PIGEON™ maintains comprehensive industrial-grade documentation:

| Category | Documents |
|---|---|
| **📦 Product** | [PRD](docs/product/PRD.md) · [MRD](docs/product/MRD.md) · [About](docs/product/ABOUT.md) · [USP](docs/product/USP.md) |
| **🔧 Engineering** | [Architecture](docs/engineering/ARCHITECTURE.md) · [Database](docs/engineering/DATABASE_SCHEMA.md) · [API](docs/engineering/API_REFERENCE.md) · [Security](docs/engineering/SECURITY.md) · [Tech Stack](docs/engineering/TECH_STACK.md) · [SRS](docs/engineering/SRS.md) · [SDD](docs/engineering/SDD.md) · [Testing](docs/engineering/TESTING_PLAN.md) · [Deployment](docs/engineering/DEPLOYMENT.md) |
| **📈 Strategy** | [Plan](docs/strategy/PLAN.md) · [Marketing](docs/strategy/MARKETING_STRATEGY.md) · [Growth](docs/strategy/GROWTH_STRATEGY.md) · [Competition](docs/strategy/COMPETITIVE_ANALYSIS.md) · [Monetization](docs/strategy/MONETIZATION.md) |
| **📋 Releases** | [Changelog](docs/releases/CHANGELOG.md) · [Release Notes](docs/releases/RELEASE_NOTES.md) · [Versioning](docs/releases/VERSIONING.md) |
| **📐 Specs** | [Communities](docs/specs/COMMUNITIES_SPEC.md) · [Linked Devices](docs/specs/LINKED_DEVICES_SPEC.md) · [JARVIS AI](docs/specs/JARVIS_AI_SPEC.md) · [Messaging](docs/specs/MESSAGING_SPEC.md) |
| **⚖️ Legal** | [Privacy Policy](docs/legal/PRIVACY_POLICY.md) · [Terms of Service](docs/legal/TERMS_OF_SERVICE.md) · [License](docs/legal/LICENSE.md) · [Copyright](docs/legal/COPYRIGHT.md) |
| **🎨 Branding** | [Brand Guidelines & Press Kit](branding/BRAND_GUIDELINES.md) |

> **30 documents** across 7 categories — full SDLC compliance

> 📖 Full documentation index: [docs/README.md](docs/README.md)

---

## 🗺️ Version Roadmap

| Version | Codename | Status | Key Features |
|---|---|---|---|
| PV-1.0 | Homing | ✅ Released | Auth, core messaging, profiles |
| PV-1.5 | Jacobin | ✅ Released | Chat enhancements, JARVIS AI foundation |
| PV-2.0 | Tumbler | ✅ Released | Groups, advanced profiles, notifications |
| **PV-2.5** | **Fantail** | **✅ Current** | **Linked devices, group roles, Glass UI, Welcome Booklet, Bug Reporting, Legal** |
| PV-3.0 | Carrier | 🚧 Next | Communities (full), media messages, storage |
| PV-4.0 | Pouter | 📋 Planned | Stories, feed, social layer |
| PV-5.0 | Roller | 📋 Planned | Audio/video calls, live streaming |
| PV-6.0 | Trumpeter | 📋 Planned | Business accounts, monetization |

### 🔮 Coming Soon (PV-3.0+)
| Feature | Version | Description |
|---|---|---|
| **Communities** | PV-3.0 | Full community system with nested groups, roles |
| **Media Storage** | PV-3.0 | Image/video sharing via Google Drive integration |
| **Stories** | PV-4.0 | Instagram-style stories with 24h expiry |
| **Social Feed** | PV-4.0 | Activity feed, highlights, moments |
| **Voice/Video Calls** | PV-5.0 | WebRTC-based real-time calls |
| **Live Streaming** | PV-5.0 | Group live streams for communities |
| **Business Accounts** | PV-6.0 | Verified profiles, analytics dashboard |
| **Payments** | PV-6.0 | In-app payments and tip system |

> 📋 Full changelog: [CHANGELOG.md](docs/releases/CHANGELOG.md)

---

## 🛡️ Security

- Firebase Security Rules (strict per-collection)
- AES-256 encryption for all stored API keys
- Secure session management with linked device tracking
- Two-factor authentication (2FA) support
- Block / report system with moderation tools
- User-owned API key model — PIGEON never accesses your AI keys
- GDPR & India DPDPA 2023 compliant

---

## 📜 License

This project is **not open-source.** The application is publicly deployed and usable by all end-users. The source code is **private** and not licensed for redistribution, modification, cloning, or redeployment by any third party.

**All rights reserved. © 2025–2026 Jaikarthick T. S.**

See [LICENSE](docs/legal/LICENSE.md) · [Terms of Service](docs/legal/TERMS_OF_SERVICE.md) · [Privacy Policy](docs/legal/PRIVACY_POLICY.md)

---

## 🐛 Bug Reporting

PIGEON includes a production-grade feedback system:
- **In-app**: Profile → Report Bug / Feedback
- Reports are saved to **Firestore**, **Google Sheets**, and **Developer Notifications**
- Developer receives instant in-app notifications for every report

---

## ❤️ Credits

Built with ❤️ using **Flutter**, **Firebase**, **Google Cloud**, **Gemini**, and **GPT** models.

Designed, engineered, and owned by **Jaikarthick T. S.** — a 14-year-old self-taught developer from Erode, Tamil Nadu, India.

| Field | Value |
|---|---|
| **PIGEON Username** | @jaikpigeon |
| **GitHub** | [@coder-mrjk](https://github.com/coder-mrjk) |
| **Instagram** | [@ton1ghtgamer_.dmg](https://instagram.com/ton1ghtgamer_.dmg) |
| **Website** | [karthix-labs.web.app](https://karthix-labs.web.app) |
| **Email** | tonightgamermrjk@gmail.com |

> ❤️ *Dedicated to my parents **P. S. Tamilselvam** & **S. Shanthi** — who believed in me and supported my dreams.*

**PIGEON™** by **KarthiX Labs** — India's proud contribution to the global social messaging landscape. 🇮🇳

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Built in India 🇮🇳</em>
</p>
