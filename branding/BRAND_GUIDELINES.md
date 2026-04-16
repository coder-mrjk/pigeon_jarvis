# 🎨 PIGEON™ — Brand Guidelines
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

## 1. Brand Identity

### 1.1 Brand Name
- **Full Name**: PIGEON™
- **Legal Name**: PIGEON™ by KarthiX Labs
- **Spelling**: Always capitalize as "PIGEON" — never "Pigeon" or "pigeon" in branding contexts
- **Trademark**: Always include ™ symbol in first use per document

### 1.2 Company
- **Company Name**: KarthiX Labs
- **Founder**: Jaikarthick T. S.
- **Website**: [karthix-labs.web.app](https://karthix-labs.web.app)

### 1.3 AI Assistant Name
- **Name**: JARVIS
- **Context**: JARVIS is PIGEON's built-in AI assistant
- **Spelling**: Always capitalize as "JARVIS"

### 1.4 Design System Name
- **Name**: PIGEON Glass
- **Description**: Premium glassmorphism design language with depth, blur, and spring-physics animations

---

## 2. Logo Usage

### 2.1 Logo Variants

| Variant | File | Usage |
|---|---|---|
| **Full Logo** (with text) | `branding/logos/pigeon_logo_full.png` | Marketing, splash screen, headers |
| **Icon Only** (no text) | `branding/logos/pigeon_icon_transparent.png` | App icon, favicon, small spaces |
| **Transparent Logo** | `branding/logos/pigeon_logo_transparent.png` | Over backgrounds, overlays |
| **JARVIS Full** | `branding/logos/jarvis_logo_full.png` | AI feature sections |
| **JARVIS Icon** | `branding/logos/jarvis_icon_transparent.png` | AI indicator, small spaces |

> **Architectural Note: `assets/images/` vs `branding/logos/`**
> - `assets/images/` is STRICTLY for images used directly within the Flutter app lifecycle. Every KB here increases the final `.apk` or `.exe` size, so it only contains absolute essentials (like `pigeon_icon_hq.png`).
> - `branding/logos/` is an external directory used for marketing, READMEs, product hunts, and social media. These large, high-resolution assets are NOT compiled into the app, keeping PIGEON lightning fast and unbloated.

### 2.2 Logo Clear Space
- Maintain a minimum clear space equal to the height of the "P" in PIGEON around all sides
- Never place the logo on a cluttered background

### 2.3 Logo Don'ts
- ❌ Do not stretch or distort the logo
- ❌ Do not change the logo colors
- ❌ Do not add effects (shadows, gradients, outlines) to the logo
- ❌ Do not rotate the logo
- ❌ Do not place on low-contrast backgrounds
- ❌ Do not use the logo as a pattern

---

## 3. Color Palette

### 3.1 Primary Colors

| Color | Name | Hex | Usage |
|---|---|---|---|
| 💙 | **PIGEON Blue** | `#5B9CF5` | Primary brand, CTAs, links |
| 🩷 | **PIGEON Rose** | `#F48FB1` | Accent, highlights, warmth |
| ⚫ | **PIGEON Black** | `#070B14` | AMOLED backgrounds |
| ⬜ | **PIGEON White** | `#F8F9FC` | Light mode backgrounds |

### 3.2 Secondary Colors

| Color | Name | Hex | Usage |
|---|---|---|---|
| 🟢 | **Success Green** | `#00D4AA` | Success states, online indicator |
| 🟡 | **Amber Accent** | `#FFB300` | Warnings, stars, highlights |
| 🔴 | **Alert Red** | `#FF3B5C` | Errors, destructive actions |
| 🟣 | **JARVIS Purple** | `#8E75B2` | AI-related surfaces |
| 🩵 | **Sky Accent** | `#7EC8E3` | Secondary highlights, badges |

### 3.3 Gradient Palettes

| Gradient | Colors | Usage |
|---|---|---|
| **Hero Gradient** | `#5B9CF5` → `#F48FB1` | Headers, splash, marketing |
| **JARVIS Gradient** | `#8E75B2` → `#5B9CF5` | AI surfaces |
| **Premium Gradient** | `#F48FB1` → `#FFB300` | Special highlights |
| **Dark Glass** | `rgba(15,25,35,0.72)` → `rgba(30,50,70,0.42)` | Dark mode surfaces |

### 3.4 Glass Surface Colors

| Context | Light Mode | Dark Mode | AMOLED |
|---|---|---|---|
| Background | `#F8F9FC` | `#0F1923` | `#000000` |
| Surface | `rgba(255,255,255,0.72)` | `rgba(30,41,59,0.72)` | `rgba(15,25,35,0.72)` |
| Card | `rgba(255,255,255,0.56)` | `rgba(30,41,59,0.56)` | `rgba(10,15,25,0.56)` |
| Border | `rgba(200,210,225,0.35)` | `rgba(100,116,139,0.18)` | `rgba(100,116,139,0.10)` |

---

## 4. Typography

### 4.1 Font Families

| Font | Weight | Usage |
|---|---|---|
| **Outfit** | Regular, Medium, SemiBold, Bold | Headings, navigation, buttons |
| **DM Sans** | Regular, Medium, SemiBold | Body text, messages, descriptions |
| **JetBrains Mono** | Regular | Code blocks, monospace content |

### 4.2 Type Scale

| Role | Font | Size | Weight |
|---|---|---|---|
| Display Large | Outfit | 32px | Bold |
| Display Medium | Outfit | 28px | SemiBold |
| Headline Large | Outfit | 24px | SemiBold |
| Headline Medium | Outfit | 20px | Medium |
| Title Large | Outfit | 18px | SemiBold |
| Title Medium | DM Sans | 16px | SemiBold |
| Body Large | DM Sans | 16px | Regular |
| Body Medium | DM Sans | 14px | Regular |
| Body Small | DM Sans | 12px | Regular |
| Label | DM Sans | 11px | Medium |
| Code | JetBrains Mono | 14px | Regular |

---

## 5. Voice & Tone

### 5.1 Brand Voice
- **Confidence** — "PIGEON does X" not "PIGEON tries to X"
- **Warmth** — Friendly and approachable, never cold or corporate
- **Intelligence** — Tech-savvy but accessible
- **Youth** — Fresh, energetic, modern
- **Pride** — Proud of being built in India by a young creator

### 5.2 Tone by Context

| Context | Tone | Example |
|---|---|---|
| Marketing | Exciting, aspirational | "Message Smarter. Connect Deeper." |
| Onboarding | Warm, welcoming | "Welcome to PIGEON — let's get you started!" |
| Error messages | Helpful, kind | "Oops! Something went wrong — let's try again" |
| Feature descriptions | Clear, benefit-focused | "JARVIS reads your chat and crafts the perfect reply" |
| Legal | Professional, clear | "We collect only the data necessary…" |
| Release notes | Enthusiastic | "PV-2.5 Fantail is here! 🦅" |

---

## 6. Badge System

| Badge | Meaning | Visual |
|---|---|---|
| ✓ **Verified** | Verified identity | Blue checkmark |
| 🚀 **Early Adopter** | Joined during beta/v1 | Rocket emoji |
| ⚡ **Power User** | High engagement | Lightning bolt |
| 🤖 **AI Expert** | Frequent JARVIS user | Robot emoji |
| 🛡️ **Moderator** | Community moderator | Shield emoji |
| 👑 **Creator** | Group/community creator | Crown in gold |
| ⭐ **Admin** | Group/community admin | Star in blue |

---

## 7. Press Kit

### 7.1 Company Information

| Field | Details |
|---|---|
| **Company** | KarthiX Labs |
| **Founder** | Jaikarthick T. S. |
| **Founded** | 2025 |
| **Location** | Erode, Tamil Nadu, India 🇮🇳 |
| **Website** | [karthix-labs.web.app](https://karthix-labs.web.app) |
| **Email** | tonightgamermrjk@gmail.com |

### 7.2 Product Information

| Field | Details |
|---|---|
| **Product** | PIGEON™ |
| **Tagline** | *"Message Smarter. Connect Deeper."* |
| **Category** | AI-Powered Social Messaging |
| **Platforms** | Android · iOS · Web · macOS · Windows · Linux |
| **Current Version** | PV-2.5 Fantail |
| **Launch Date** | January 26, 2026 (India Republic Day) |
| **App URL** | [ai-pigeon.web.app](https://ai-pigeon.web.app) |
| **Price** | Free (No ads. No subscriptions.) |

---

## 8. Creator Biography

**Jaikarthick T. S.** is a 14-year-old self-taught developer and the founder of **KarthiX Labs**, based in Erode, Tamil Nadu, India. At an age when most teenagers are still exploring the basics of programming, Jaikarthick has single-handedly designed, engineered, and deployed **PIGEON™** — a full-scale, cross-platform, AI-first social messaging super-app built with Flutter, Firebase, and Google Cloud.

PIGEON™ is not a school project or a prototype — it is a production-grade application with **200+ features**, running on **6 platforms**, integrating advanced AI capabilities through Google Gemini and OpenAI GPT, and featuring a custom-designed glassmorphism UI system called **PIGEON Glass**.

Jaikarthick's story represents the power of self-learning, determination, and the democratization of technology — proving that age is no barrier to building world-class software.

---

## 9. Product Descriptions

### Short (50 words)
PIGEON™ is an AI-powered social messaging super-app built by a 14-year-old Indian developer. It combines real-time messaging, JARVIS AI assistant, groups, communities, and a premium Glass design system into one cross-platform app — challenging WhatsApp, Telegram, and Instagram DMs.

### Medium (100 words)
PIGEON™ is The world's first AI-first social messaging super-app, created single-handedly by 14-year-old developer Jaikarthick T. S. Built with Flutter, Firebase, and Google Cloud, it unifies the best features of WhatsApp, Telegram, Instagram DMs, and Discord into a single, beautifully designed application. With 200+ features including real-time messaging, the JARVIS AI assistant (powered by users' own Gemini/GPT keys), group chats, community systems, and the premium PIGEON Glass design language, it runs on Android, iOS, Web, Windows, macOS, and Linux. Free, ad-free, and proudly made in India.

### Long (200 words)
PIGEON™ is a next-generation, cross-platform social messaging super-app that redefines what a messaging application can be. Created entirely by 14-year-old self-taught developer Jaikarthick T. S. from Erode, India, PIGEON™ represents the work of a single visionary who has built what entire teams at major tech companies are still trying to achieve.

The app features over 200 production-ready features across real-time 1:1 messaging, group chats with role-based permissions, community systems, and deep AI integration through JARVIS — an intelligent assistant that lives inside every conversation. Unlike any competitor, PIGEON™ uses a user-owned API key model, where each user powers JARVIS with their own Google Gemini and OpenAI GPT keys, eliminating AI infrastructure costs entirely.

Every surface of PIGEON™ is built on the custom PIGEON Glass Design System — an Apple-inspired glassmorphism language featuring translucent surfaces, spring-physics animations, and support for Light, Dark, and True AMOLED themes. The app runs identically across Android, iOS, Web, Windows, macOS, and Linux from a single Flutter codebase.

PIGEON™ is free, ad-free, subscription-free, and carries zero platform costs for AI. It is proudly built in India, for the world.

---

## 10. Key Statistics

| Metric | Value |
|---|---|
| Total features (live) | 200+ |
| Supported platforms | 6 |
| AI models integrated | 2 (Gemini + GPT) |
| AI persona modes | 8 |
| Lines of Dart code | 50,000+ |
| Developer age | 14 years old |
| Development team size | 1 (solo developer) |
| Price | Free |
| Ads | None |
| Subscription required | No |

---

## 11. Boilerplate Text

### For Media Use
> **PIGEON™** is an AI-powered social messaging super-app created by 14-year-old Indian developer Jaikarthick T. S. under KarthiX Labs. Featuring 200+ features, JARVIS AI integration, and a premium glassmorphism design system, PIGEON™ runs on all 6 major platforms. Free and ad-free. More at ai-pigeon.web.app.

### For Technical Media
> Built with Flutter 3.x, Firebase, and Google Cloud, PIGEON™ is a full-scale social messaging platform created single-handedly by a teenage developer. Its unique user-owned API key model for AI and custom Glass Design System set it apart from every competitor in the messaging space.

### Social Media
| Platform | Handle / URL |
|---|---|
| **GitHub** | [@coder-mrjk](https://github.com/coder-mrjk) |
| **Instagram** | [@ton1ghtgamer_.dmg](https://instagram.com/ton1ghtgamer_.dmg) |
| **Website** | [karthix-labs.web.app](https://karthix-labs.web.app) |
| **App** | [ai-pigeon.web.app](https://ai-pigeon.web.app) |
| **Email** | tonightgamermrjk@gmail.com |

---

### Related Documents
- [Marketing Strategy](../docs/strategy/MARKETING_STRATEGY.md) — User acquisition & brand positioning
- [Growth Strategy](../docs/strategy/GROWTH_STRATEGY.md) — Scaling metrics & network effects
- [Competitive Analysis](../docs/strategy/COMPETITIVE_ANALYSIS.md) — Market positioning
- [About](../docs/product/ABOUT.md) — Product identity & mission

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Brand Guidelines & Press Kit</em>
</p>
