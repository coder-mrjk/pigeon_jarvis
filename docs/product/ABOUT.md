# 📘 PIGEON™ — Help & About
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

> **PIGEON™** is a next-generation, AI-first social messaging super-app built with Flutter, Firebase, and Google Cloud.  
> © 2025–2026 Jaikarthick T. S. All Rights Reserved.

---

## App Identity

| Field | Value |
|---|---|
| **Product Name** | PIGEON™ |
| **Version** | PV-2.5 Fantail |
| **Build** | 2026.04.15 |
| **Platform** | Android · iOS · Web · Windows · macOS · Linux |
| **Engine** | Flutter 3.x · Firebase · Google Cloud · Gemini · OpenAI GPT |
| **Bundle ID (Android)** | `com.karthi.pigeon` |
| **Publisher** | Jaikarthick T. S. · KarthiX Labs |
| **Country** | India 🇮🇳 |
| **Launch** | Republic Day 2026 (January 26, 2026) |
| **Website** | [ai-pigeon.web.app](https://ai-pigeon.web.app) |
| **Company** | [KarthiX Labs](https://karthix-labs.web.app) |

---

## What is PIGEON™?

PIGEON™ is the world's first AI-first social messaging super-app — a single application that unifies real-time messaging, AI assistance, group communication, community building, and a rich social identity layer.

Unlike WhatsApp, Telegram, or Discord — where AI is bolted on as an afterthought — PIGEON builds every surface around AI from day one. Your personal AI assistant, JARVIS, lives inside every conversation and is powered by your own Gemini and OpenAI GPT API keys.

**PIGEON™ is free to use. No subscription. No ads.**

---

## Core Features

### 💬 Messaging
- Real-time 1:1 and group chats
- Read receipts, typing indicators, delivery status
- Message reactions, replies, starring, and pinning
- Chat search, clear, delete
- Smart AI message suggestions

### 🤖 JARVIS AI
- Embedded AI assistant in every chat, group, and community
- Invoke with `@JarvisAI` mid-conversation
- 8 persona modes: Casual · Professional · Creative · Debate · Storyteller · Study/Quiz · ELI5 · Writing Assistant
- Powered by **your own** Gemini and OpenAI GPT API keys
- Your keys are AES-256 encrypted and stored only in your Firebase account

### 👥 Groups & Communities
- Create or join groups and communities
- Admin roles, member management, moderation
- AI-assisted community moderation and summarisation

### 🔒 Privacy & Security
- End-to-end session management with device tracking
- See all active logged-in devices under **Linked Devices**
- Remotely remove sessions from the Linked Devices screen
- No server-side AI key storage — keys are user-owned

### 🎨 Glass Design System
- Apple Tahoe-inspired liquid glassmorphism UI
- Light · Dark · True AMOLED theme support
- 60fps spring-physics animations across all platforms

---

## JARVIS AI — Powered by You

JARVIS is PIGEON's built-in AI engine. It runs on the user's own API keys, meaning:

1. You own the AI quota — no shared pool, no throttling from our side
2. PIGEON never logs, reads, or stores your prompts
3. Gemini is the primary model; OpenAI GPT-4o is the fallback
4. Switch models anytime in **Settings → AI Keys**

> **Your data stays yours. Always.**

---

## Privacy Policy (Summary)

PIGEON™ collects the minimum data required to operate the service:

| Data | Purpose | Stored Where |
|---|---|---|
| Email address | Authentication | Firebase Auth |
| Display name / username | Profile & messaging | Firestore |
| Messages | Chat delivery | Firestore (your account) |
| AI API keys | JARVIS AI | Firestore (AES-256 encrypted) |
| Online status / last seen | Presence indicators | Firestore |
| Device session info | Linked Devices screen | Firestore |

**We do not:**
- Sell your data to any third party
- Read or process your messages for advertising
- Store your AI keys in plain text at any point
- Share your account data without your consent

For the full Privacy Policy, visit: [ai-pigeon.web.app/privacy](https://ai-pigeon.web.app/privacy) *(coming soon)*

---

## Terms of Use (Summary)

By using PIGEON™, you agree to:
- Use the app for lawful communication only
- Not impersonate other users or harass members of the community
- Not reverse-engineer, copy, or redistribute any part of the app
- Take responsibility for the API keys you add to your account

PIGEON™ reserves the right to suspend accounts that violate community standards.

Full Terms of Use: [ai-pigeon.web.app/terms](https://ai-pigeon.web.app/terms) *(coming soon)*

---

## Data & Storage

- **Messages** are stored in your Firebase account. You own them.
- **Deleting a chat** removes it permanently from Firestore.
- **Account deletion** removes all associated Firestore data.
- **AI keys** can be deleted from **Settings → AI Keys** at any time.
- PIGEON does not retain backups of user data beyond what Firebase manages.

---

## Linked Devices & Sessions

PIGEON tracks every device and browser where you are logged in.

- Navigate to **Settings → Linked Devices** to see all active sessions
- Each session shows the device name, platform, browser, login method, and last activity time
- You can **remotely log out** any session from this screen
- Your current device is marked with a **"This Device"** badge
- Sessions expire automatically if inactive for 30 days

---

## Frequently Asked Questions

**Q: Is PIGEON™ free?**  
A: Yes. PIGEON is completely free. There are no subscriptions, paid tiers, or in-app purchases.

**Q: How does JARVIS AI work?**  
A: JARVIS uses the API keys you provide in Settings → AI Keys. Your keys are encrypted and stored in Firebase. PIGEON's servers never receive your raw keys.

**Q: Can I use PIGEON on multiple devices?**  
A: Yes. Log in on as many devices as you want. Manage sessions under Settings → Linked Devices.

**Q: Are my messages private?**  
A: Your messages are stored in Firebase Firestore under your account. PIGEON does not read or process your messages.

**Q: How do I delete my account?**  
A: Go to **Settings → Account → Delete Account**. This permanently removes all your data from Firestore.

**Q: What happens if I lose access to my email?**  
A: Contact support at **tonightgamermrjk@gmail.com** for account recovery assistance.

**Q: Where can I report a bug?**  
A: Use the **Feedback** option in Settings, or email **tonightgamermrjk@gmail.com**.

---

## Support & Contact

| Type | Contact |
|---|---|
| **General Support** | tonightgamermrjk@gmail.com |
| **Account Recovery** | tonightgamermrjk@gmail.com |
| **Security / Vulnerability** | tonightgamermrjk@gmail.com |
| **Bug Reports** | In-app Feedback or email above |
| **Website** | [ai-pigeon.web.app](https://ai-pigeon.web.app) |

Response time: typically within 24–48 hours.

---

## Open Source Acknowledgements

PIGEON™ is built on top of many excellent open-source libraries and services. We gratefully acknowledge:

| Library | License | Purpose |
|---|---|---|
| Flutter | BSD-3-Clause | Cross-platform UI framework |
| Firebase SDK | Apache 2.0 | Backend, Auth, Firestore |
| go_router | BSD-3-Clause | Declarative navigation |
| flutter_riverpod | MIT | State management |
| flutter_animate | MIT | Animation system |
| google_fonts | Apache 2.0 | Typography (Outfit, DM Sans) |
| device_info_plus | BSD-3-Clause | Device session tracking |
| shared_preferences | BSD-3-Clause | Local session ID storage |
| uuid | MIT | Session UUID generation |
| gap | MIT | Layout spacing |

Full license texts are available in the app's open-source license viewer (Settings → About → Open Source Licenses).

---

## Third-Party Services

PIGEON™ integrates with the following third-party platforms:

| Service | Provider | Purpose |
|---|---|---|
| Firebase Auth | Google LLC | Authentication |
| Cloud Firestore | Google LLC | Real-time database |
| Google Cloud Functions | Google LLC | AI routing (optional) |
| Gemini API | Google DeepMind | Primary AI model (user key) |
| OpenAI GPT API | OpenAI Inc. | Fallback AI model (user key) |
| Google Sign-In | Google LLC | OAuth 2.0 login |
| Google Fonts CDN | Google LLC | Typography delivery |

The use of these services is governed by their respective privacy policies and terms of service.

---

## Version History

| Version | Codename | Release | Highlights |
|---|---|---|---|
| **PV-BETA** | — | Jan 1, 2026 | Initial beta, basic auth & messaging |
| **PV-1.0** | Homing | Jan 26, 2026 | Core messaging, profiles, social graph |
| **PV-1.5** | Jacobin | Feb 15, 2026 | JARVIS AI, API keys, privacy controls |
| **PV-2.0** | Tumbler | Mar 15, 2026 | Groups, communities foundation |
| **PV-2.5** | Fantail | Apr 15, 2026 | Linked devices, group roles, Glass UI overhaul |
| **PV-3.0** | Carrier *(upcoming)* | Q2 2026 | Communities (full), media, storage |
| **PV-4.0** | Pouter *(upcoming)* | Q3 2026 | Stories, feed, social layer |
| **PV-5.0** | Roller *(upcoming)* | Q4 2026 | Audio/video calls, live streaming |

---

## Ownership & Legal

**PIGEON™** — including its source code, assets, branding, AI integration, design system (PIGEON Glass), infrastructure, and all related intellectual property — is the **exclusive property of the creator.**

### Creator & Sole Owner
**Jaikarthick T. S.** — 14-year-old self-taught developer from Erode, Tamil Nadu, India
- App Creator & Architect
- Lead Developer & Product Designer
- AI Integration Engineer
- Founder, KarthiX Labs

| Field | Value |
|---|---|
| **PIGEON Username** | @jaikpigeon |
| **PIGEON Display Name** | JAI KARTHICK T.S |
| **PIGEON UID** | tnP7tpZbYzMZ4TVLGwpHV8kUvI23 |

| Platform | Link |
|---|---|
| **GitHub** | [@coder-mrjk](https://github.com/coder-mrjk) |
| **Instagram** | [@ton1ghtgamer_.dmg](https://instagram.com/ton1ghtgamer_.dmg) |
| **Website** | [karthix-labs.web.app](https://karthix-labs.web.app) |
| **App** | [ai-pigeon.web.app](https://ai-pigeon.web.app) |
| **Email** | tonightgamermrjk@gmail.com |

### Parents' Dedication
> ❤️ *Dedicated to my father **P. S. Tamilselvam** and my mother **S. Shanthi** — who believed in me and supported my dreams from the very beginning. PIGEON exists because of their unwavering love and faith.*

### Intellectual Property Notice

No part of PIGEON™ may be copied, redistributed, reverse-engineered, cloned, forked, sold, sublicensed, or deployed by any third party without **explicit written permission** from the owner.

PIGEON™ is a publicly deployed application open for use by all end-users. End-user usage rights do not extend to the source code, infrastructure, or intellectual property.

> **PIGEON™** is a registered trademark of Jaikarthick T. S.

---

## Positioning Statement

> *"The world's most intelligent social messenger — AI-first, glass-beautiful, user-powered."*

PIGEON doesn't just add AI to messaging. It builds messaging around AI.

---

*© 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.*  
*PIGEON™ PV-2.5 Fantail · Built in India 🇮🇳*

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Help & About</em>
</p>
