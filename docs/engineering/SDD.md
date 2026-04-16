# 📐 PIGEON™ — Software Design Document
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

### High-Level & Detailed Design
### Version PV-2.5 Fantail
### © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

## 1. System Architecture

### 1.1 Architecture Pattern
PIGEON uses a **Clean Architecture** approach with clear separation of concerns:

```
┌──────────────────────────────────────────┐
│              Presentation Layer          │
│  (Screens, Widgets, Animations, Theme)   │
├──────────────────────────────────────────┤
│              State Management            │
│     (Riverpod — Providers & Notifiers)   │
├──────────────────────────────────────────┤
│              Business Logic              │
│        (Services — Auth, User, Chat)     │
├──────────────────────────────────────────┤
│              Data Layer                  │
│   (Firebase Auth, Firestore, Models)     │
├──────────────────────────────────────────┤
│              External APIs               │
│     (Google Gemini, OpenAI, EmailJS)     │
└──────────────────────────────────────────┘
```

### 1.2 Directory Structure
```
lib/
├── src/
│   ├── models/          # Data models (UserModel, ChatModel, etc.)
│   ├── services/        # Business logic (FirestoreService, AuthService)
│   ├── state/           # Riverpod providers (auth, chat, session)
│   ├── pages/           # Screen implementations
│   │   ├── auth/        # Login, Register, Onboarding, Welcome Booklet
│   │   ├── home/        # Main home screen
│   │   ├── chat/        # Chat screen, message widgets
│   │   ├── groups/      # Groups, Communities
│   │   ├── ai/          # JARVIS AI screen
│   │   ├── profile/     # Profile, Settings, About, Help, Guide, Feedback
│   │   ├── search/      # User/message search
│   │   └── legal/       # Privacy Policy, Terms of Service
│   ├── router/          # GoRouter configuration
│   ├── theme/           # PIGEON Glass Design System
│   └── widgets/         # Reusable components (Glass cards, buttons)
├── main.dart            # App entry point
└── firebase_options.dart # Firebase configuration
```

---

## 2. Component Design

### 2.1 Authentication Flow
```
App Launch → Splash Screen
         ├── First-Time User → Welcome Booklet → Login
         ├── Returning User (not logged in) → Login
         ├── Logged in (no profile) → Onboarding Wizard
         └── Logged in (has profile) → Home
```

### 2.2 State Management Architecture
| Provider | Type | Purpose |
|---|---|---|
| `authProvider` | `StateNotifierProvider` | Auth state (unauthenticated/authenticated/onboarding) |
| `firebaseAuthProvider` | `Provider` | Firebase Auth service instance |
| `userServiceProvider` | `Provider` | User CRUD operations |
| `firestoreServiceProvider` | `Provider` | Firestore operations |
| `chatListProvider` | `StreamProvider` | Real-time chat list |
| `messagesProvider` | `StreamProvider` | Real-time messages per chat |
| `themeProvider` | `StateNotifierProvider` | Theme mode (light/dark/amoled) |

### 2.3 Data Flow — Messaging
```
User types message
    → TextEditingController
    → ChatScreen._sendMessage()
    → FirestoreService.sendMessage()
    → Firestore write (chats/{chatId}/messages/)
    → StreamProvider detects change
    → UI auto-rebuilds with new message
    → Recipient sees message in real-time
```

### 2.4 AI Flow — JARVIS
```
User sends prompt (or @JarvisAI mention)
    → Decrypt API key (AES-256)
    → Select provider (Gemini first, GPT fallback)
    → HTTP POST to API endpoint
    → Stream response word-by-word
    → Display in chat bubble with typing animation
    → Save AI response to Firestore (chat message)
```

---

## 3. Database Design

### 3.1 Firestore Collections
| Collection | Document ID | Key Fields |
|---|---|---|
| `users` | `{uid}` | displayName, username, email, bio, avatarType, avatarValue |
| `chats` | `{chatId}` | participants, lastMessage, lastMessageTime, typing |
| `chats/{chatId}/messages` | `{messageId}` | senderId, text, timestamp, isEdited, replyTo |
| `groups` | `{groupId}` | name, description, creatorId, members, admins |
| `groups/{groupId}/messages` | `{messageId}` | Same as chat messages |
| `communities` | `{communityId}` | name, description, creatorId, groupIds |
| `feedback` | `{feedbackId}` | type, subject, message, userId, deviceInfo, status |
| `sessions` | `{sessionId}` | userId, deviceName, platform, lastActive |

### 3.2 Security Rules Strategy
- Users can only read/write their own profile
- Chat participants can only read their shared chats
- Group members can read group messages; only members can write
- Feedback collection: authenticated users can create, only admin can read all

---

## 4. UI Design System — PIGEON Glass

### 4.1 Color Tokens
| Token | Light | Dark | Usage |
|---|---|---|---|
| `primaryBlue` | `#5B9CF5` | `#5B9CF5` | Primary actions, links |
| `accentPink` | `#F48FB1` | `#F48FB1` | Gradients, highlights |
| `violet` | `#9D4EFF` | `#9D4EFF` | AI features, secondary |
| `aiCyan` | `#4DD0E1` | `#4DD0E1` | JARVIS-specific |
| `green` | `#66BB6A` | `#66BB6A` | Success, privacy |
| `amber` | `#FFB74D` | `#FFB74D` | Warnings, tips |
| `bgBase` | `#F8FAFF` | `#0D1117` | Background |

### 4.2 Typography
- **Headlines**: Outfit (700-800 weight)
- **Body text**: DM Sans (400-600 weight)
- **Code/Mono**: DM Mono

### 4.3 Component Library
| Component | File | Usage |
|---|---|---|
| `GlassCard` | `glass_card.dart` | All card containers |
| `GlassInputField` | `glass_input_field.dart` | Text inputs |
| `GlassNavigationBar` | `glass_navigation_bar.dart` | Bottom navigation |

---

## 5. API Design

### 5.1 EmailJS Integration
```
POST https://api.emailjs.com/api/v1.6/email/send
Body: { service_id, template_id, user_id, template_params }
```

### 5.2 Google Sheets Integration
```
POST https://script.google.com/macros/s/{SCRIPT_ID}/exec
Body: { firestoreId, type, subject, message, userId, ... }
```

### 5.3 AI Providers
| Provider | Endpoint | Model |
|---|---|---|
| Google Gemini | `generativelanguage.googleapis.com` | gemini-2.0-flash |
| OpenAI GPT | `api.openai.com/v1/chat/completions` | gpt-4o-mini |

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Software Design Document</em>
</p>
