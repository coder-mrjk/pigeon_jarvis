# 🔐 PIGEON™ — Security Architecture
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

## 1. Security Principles

| Principle | Implementation |
|---|---|
| **Zero Trust** | Every request validated via Firebase Auth token |
| **Data Isolation** | Users can only access their own data |
| **Encryption at Rest** | API keys AES-256 encrypted in Firestore |
| **Encryption in Transit** | All communications over HTTPS/TLS |
| **Least Privilege** | Firestore rules enforce minimal access |
| **User Control** | Users own and control their data and AI keys |

---

## 2. Authentication

### 2.1 Methods
- **Google OAuth 2.0** — Primary authentication via Google Sign-In
- **Email/Password** — Traditional registration with email verification

### 2.2 Session Management
- Firebase Auth session tokens with automatic refresh
- Device session tracking in `users/{userId}/sessions`
- Remote session invalidation (linked devices logout)
- Session expiry after 30 days of inactivity

---

## 3. AI API Key Security

| Layer | Protection |
|---|---|
| **Input** | Key masked in UI (shows only last 4 chars) |
| **Validation** | Test request before storing |
| **Storage** | AES-256 encrypted in Firestore subcollection |
| **Local Cache** | Flutter Secure Storage (device-level encryption) |
| **Server Access** | Cloud Functions decrypt server-side only |
| **Transit** | Never transmitted in plain text |
| **Logging** | Never logged or visible to platform owner |
| **Deletion** | User can delete keys anytime |

---

## 4. Firestore Security Rules

Access controls enforced at the database level:
- Users can only read/write their own profile
- Chat messages accessible only to chat members
- Group settings modifiable only by creator/admin
- API keys accessible only by the key owner
- Feedback submissions allowed by any authenticated user

---

## 5. Compliance

| Regulation | Status |
|---|---|
| **India DPDPA 2023** | ✅ Compliant |
| **India IT Act 2000** | ✅ Compliant |
| **GDPR** | ✅ Compatible |
| **Data Minimization** | ✅ Only essential data collected |
| **Right to Deletion** | ✅ Full account deletion available |
| **Data Portability** | ✅ Export feature planned |

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Security Architecture</em>
</p>
