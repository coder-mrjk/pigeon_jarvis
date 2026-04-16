# 🏛️ PIGEON™ — System Architecture
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

## 1. Architecture Overview

PIGEON™ follows a **client-server architecture** powered by Firebase's Backend-as-a-Service (BaaS) model. The Flutter client communicates directly with Firebase services for real-time data, while Cloud Functions handle server-side logic such as AI routing, notifications, and business rules.

```mermaid
graph TB
    subgraph Client["🖥️ Flutter Client (6 Platforms)"]
        UI["UI Layer<br/>PIGEON Glass Design System"]
        State["State Layer<br/>Riverpod Providers"]
        Services["Service Layer<br/>Firebase SDK + API Clients"]
        Router["Navigation<br/>GoRouter"]
    end

    subgraph Firebase["☁️ Firebase / Google Cloud"]
        Auth["Firebase Auth"]
        Firestore["Cloud Firestore"]
        FCM["Cloud Messaging"]
        Functions["Cloud Functions"]
    end

    subgraph AI["🤖 AI Providers"]
        Gemini["Google Gemini API"]
        GPT["OpenAI GPT API"]
    end

    UI --> State
    State --> Services
    Services --> Auth
    Services --> Firestore
    Services --> FCM
    Services --> Functions
    Functions --> Gemini
    Functions --> GPT
```

---

## 2. Layer Architecture

### 2.1 Presentation Layer (UI)
- **Framework**: Flutter 3.x with Material Design 3
- **Design System**: PIGEON Glass (glassmorphism components)
- **Components**: Glass widgets (GlassCard, GlassAppBar, GlassNavigationBar, etc.)
- **Advanced UX**: Markdown Rich Text Parser, Desktop Keyboard Event Listeners, Tips Engine
- **Animations**: flutter_animate with spring-physics curves
- **Typography**: Google Fonts (Outfit, DM Sans, JetBrains Mono)

### 2.2 State Management Layer
- **Framework**: Flutter Riverpod 2.x
- **Pattern**: Provider-based reactive state
- **Key Providers**:
  - `authStateProvider` — Authentication state
  - `chatProviders` — Chat data streams
  - `sessionProviders` — Device session management

### 2.3 Service Layer
- **FirestoreService** — All Firestore CRUD operations (~53KB, comprehensive)
- **UserService** — User profile, follow/friend system, privacy settings
- **SessionService** — Device session tracking, linked devices
- **NotificationService** — Push notification management
- **FirebaseAuthService** — Authentication flows
- **DeviceInfoHelper** — Cross-platform device information collection

### 2.4 Navigation Layer
- **Router**: GoRouter with declarative routes
- **Guards**: Authentication-based redirect (unauthenticated → login)
- **Deep Linking**: Supported for profiles, chats, groups

---

## 3. Data Flow Architecture

### 3.1 Real-Time Messaging
```mermaid
sequenceDiagram
    participant A as User A (Sender)
    participant FS as Cloud Firestore
    participant B as User B (Receiver)

    A->>FS: Write message to chats/{chatId}/messages
    FS-->>B: Real-time snapshot listener triggers
    B->>FS: Update read receipt (isReadBy)
    FS-->>A: Read receipt update received
```

### 3.2 JARVIS AI Request Flow
```mermaid
sequenceDiagram
    participant U as User
    participant C as Flutter Client
    participant CF as Cloud Function
    participant FS as Firestore
    participant AI as Gemini/GPT API

    U->>C: Send AI prompt
    C->>CF: HTTPS callable (auth token + prompt)
    CF->>FS: Fetch user's encrypted API keys
    CF->>CF: Decrypt keys server-side
    CF->>AI: Call Gemini API (user's key)
    alt Gemini fails
        CF->>AI: Fallback to OpenAI (user's key)
    end
    AI-->>CF: Stream response
    CF-->>C: Stream response to client
    C-->>U: Display word-by-word
```

### 3.3 Authentication Flow
```mermaid
sequenceDiagram
    participant U as User
    participant C as Flutter Client
    participant FA as Firebase Auth
    participant FS as Firestore

    U->>C: Login (Google/Email)
    C->>FA: Authenticate
    FA-->>C: Auth token + User ID
    C->>FS: Check user document exists
    alt New User
        C->>C: Navigate to Onboarding
        C->>FS: Create user document
    end
    C->>FS: Create device session
    C->>C: Navigate to Home
```

---

## 4. Project Structure

```
lib/
├── main.dart                    # App entry point
├── app.dart                     # MaterialApp configuration
├── firebase_options.dart        # Firebase configuration
└── src/
    ├── models/                  # Data models (Dart classes)
    │   ├── ai_models.dart       # AI conversation models
    │   ├── chat_model.dart      # Chat & message models
    │   ├── community_model.dart # Community data model
    │   ├── device_session_model.dart # Device session model
    │   ├── friend_request_model.dart # Follow/friend request model
    │   ├── group_invitation_model.dart # Group invitation model
    │   ├── group_model.dart     # Group data model
    │   └── user_model.dart      # User profile model
    ├── services/                # Business logic & API layer
    │   ├── firestore_service.dart # Firestore CRUD operations
    │   ├── user_service.dart    # User management
    │   ├── session_service.dart # Device sessions
    │   ├── notification_service.dart # Push notifications
    │   ├── firebase_auth_service.dart # Authentication
    │   ├── device_info_helper.dart # Device detection
    │   ├── mock_data.dart       # Development mock data
    │   ├── web_notification_html.dart # Web notifications
    │   └── web_notification_stub.dart # Web notification stub
    ├── state/                   # State management (Riverpod)
    │   ├── auth_state.dart      # Auth state provider
    │   ├── chat_providers.dart  # Chat data providers
    │   └── session_providers.dart # Session providers
    ├── theme/                   # Design system
    │   ├── pigeon_theme.dart    # Theme data builder
    │   ├── pigeon_colors.dart   # Color palette definitions
    │   ├── pigeon_typography.dart # Typography scale
    │   ├── pigeon_spacing.dart  # Spacing tokens
    │   └── theme_notifier.dart  # Theme state notifier
    ├── widgets/                 # Reusable UI components
    │   ├── glass/               # PIGEON Glass components
    │   │   ├── glass_app_bar.dart
    │   │   ├── glass_button.dart
    │   │   ├── glass_card.dart
    │   │   ├── glass_fab.dart
    │   │   ├── glass_input_field.dart
    │   │   ├── glass_message_bubble.dart
    │   │   ├── glass_navigation_bar.dart
    │   │   └── glass_sheet.dart
    │   ├── avatar_widget.dart
    │   ├── badge_widget.dart
    │   ├── create_bottom_sheet.dart
    │   ├── development_dialog.dart
    │   ├── empty_state_widget.dart
    │   ├── note_viewer_modal.dart
    │   ├── pigeon_emoji_picker.dart
    │   └── typing_indicator.dart
    ├── router/                  # Navigation
    │   └── router.dart
    └── pages/                   # Screen definitions
        ├── auth/                # Authentication screens
        ├── home/                # Main dashboard
        ├── chat/                # 1:1 messaging
        ├── groups/              # Groups & communities
        ├── ai/                  # JARVIS AI
        ├── profile/             # Profile & settings
        ├── search/              # Search
        └── placeholder_screen.dart
```

---

## 5. Firebase Service Map

| Service | Collection/Endpoint | Purpose |
|---|---|---|
| **Firestore** | `users/{userId}` | User profiles, settings, social graph |
| **Firestore** | `users/{userId}/apiKeys` | Encrypted Gemini + OpenAI keys |
| **Firestore** | `users/{userId}/sessions` | Active device sessions |
| **Firestore** | `chats/{chatId}` | Chat metadata |
| **Firestore** | `chats/{chatId}/messages` | Messages per chat |
| **Firestore** | `groups/{groupId}` | Group metadata and settings |
| **Firestore** | `communities/{communityId}` | Community containers |
| **Firestore** | `ai_conversations/{userId}/threads` | JARVIS AI threads |
| **Firestore** | `notifications/{userId}` | Notification preferences and logs |
| **Auth** | — | Google OAuth + Email/Password |
| **FCM** | — | Push notifications |
| **Functions** | `callJarvis` | AI proxy (key decryption + routing) |

---

## 6. Security Architecture

```mermaid
graph LR
    subgraph Client
        A["Flutter App"] --> B["Firebase Auth Token"]
    end
    subgraph Security
        B --> C["Firebase Security Rules"]
        C --> D["Per-User Data Isolation"]
        B --> E["Cloud Function Auth Verify"]
        E --> F["Key Decryption (Server-Side)"]
    end
    subgraph Data
        D --> G["Firestore Documents"]
        F --> H["AI API Call (User's Key)"]
    end
```

Key security principles:
- **Zero Trust**: Every request validated via Firebase Auth token
- **Data Isolation**: Users can only access their own data (Security Rules)
- **Key Security**: API keys encrypted at rest, decrypted only server-side
- **Session Control**: Remote logout via linked devices management

---

## 7. Cross-Platform Strategy

| Platform | Build Target | Special Considerations |
|---|---|---|
| Android | APK / AAB | google-services.json, FCM |
| iOS | IPA | GoogleService-Info.plist, APNs |
| Web | PWA | CORS for Cloud Functions, service worker |
| macOS | .app bundle | Entitlements, App Sandbox |
| Windows | MSIX | Desktop layout adaptations |
| Linux | Snap/AppImage | GTK theme integration |

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · System Architecture</em>
</p>
