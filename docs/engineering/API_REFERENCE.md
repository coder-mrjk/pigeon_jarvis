# 🔌 PIGEON™ — API Reference
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

## Overview

PIGEON™ uses Firebase Cloud Functions as its serverless backend for operations that cannot be performed client-side, primarily AI request routing and notification delivery.

---

## Cloud Functions

### 1. `callJarvis` — AI Request Proxy

Proxies AI requests using the user's own encrypted API keys.

**Type**: HTTPS Callable
**Auth**: Required (Firebase Auth token)

#### Request
```json
{
  "prompt": "User's message or question",
  "threadId": "conversation-thread-id",
  "provider": "gemini | openai | auto",
  "personaMode": "casual | professional | creative | debate | storyteller | study | eli5 | writing",
  "context": ["array of recent messages for context"],
  "systemPrompt": "optional custom system prompt"
}
```

#### Response (Streamed)
```json
{
  "content": "AI response text (streamed word-by-word)",
  "provider": "gemini | gpt",
  "tokensUsed": 150,
  "latencyMs": 1200
}
```

#### Error Codes
| Code | Meaning |
|---|---|
| `NO_API_KEYS` | User has not configured any API keys |
| `INVALID_GEMINI_KEY` | Gemini key validation failed |
| `INVALID_OPENAI_KEY` | OpenAI key validation failed |
| `QUOTA_EXCEEDED` | Both API quotas exhausted |
| `AUTH_REQUIRED` | No valid Firebase Auth token |
| `RATE_LIMITED` | Too many requests per minute |

---

### 2. `sendNotification` — Push Notification

Sends FCM push notifications to target users.

**Type**: Firestore Trigger (on document write)
**Auth**: System-level (triggered by Firestore writes)

#### Trigger Events
- New message in chat
- Group invitation received
- Community invitation received
- Follow request received
- Join request (for community creators)

---

### 3. `validateApiKey` — Key Validation

Tests an API key with a minimal request before storing.

**Type**: HTTPS Callable
**Auth**: Required

#### Request
```json
{
  "provider": "gemini | openai",
  "apiKey": "raw-api-key-to-validate"
}
```

#### Response
```json
{
  "valid": true,
  "provider": "gemini",
  "model": "gemini-1.5-pro"
}
```

---

## Client-Side Services

All Firestore operations are handled client-side through the service layer:

| Service | File | Operations |
|---|---|---|
| **FirestoreService** | `firestore_service.dart` | All CRUD operations for all collections |
| **UserService** | `user_service.dart` | Profile, follow/friend, privacy management |
| **SessionService** | `session_service.dart` | Device session CRUD, linked devices |
| **NotificationService** | `notification_service.dart` | FCM token management, notification handling |
| **FirebaseAuthService** | `firebase_auth_service.dart` | Google OAuth, email/password auth flows |

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · API Reference</em>
</p>
