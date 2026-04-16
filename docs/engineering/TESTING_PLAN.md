# 🧪 PIGEON™ — Testing Plan
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

### Quality Assurance & Testing Strategy
### © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

## 1. Testing Overview

| Category | Strategy | Status |
|---|---|---|
| **Unit Tests** | Widget/logic tests via `flutter_test` | 🟡 Planned |
| **Integration Tests** | End-to-end user flow tests | 🟡 Planned |
| **Manual Testing** | Developer-driven functional testing | ✅ Active |
| **UI/UX Testing** | Cross-browser/device visual testing | ✅ Active |
| **Performance Testing** | Firebase read/write benchmarks | 🟡 Planned |
| **Security Testing** | Auth flow, API key encryption audit | ✅ Active |

---

## 2. Test Scope

### 2.1 Authentication Module
| Test Case | Type | Priority |
|---|---|---|
| Email/password sign-up creates Firestore user | Integration | 🔴 Critical |
| Google Sign-In creates Firestore user | Integration | 🔴 Critical |
| Duplicate username rejected during onboarding | Unit | 🔴 Critical |
| Duplicate display name rejected | Unit | 🟡 High |
| Forgot password sends reset email | Manual | 🟡 High |
| Session persistence after app close | Manual | 🔴 Critical |
| Multi-device session management | Integration | 🟡 High |

### 2.2 Messaging Module
| Test Case | Type | Priority |
|---|---|---|
| Real-time message delivery | Integration | 🔴 Critical |
| Message edit within 15-min window | Unit | 🟡 High |
| Message delete removes from Firestore | Integration | 🔴 Critical |
| Typing indicator updates in real-time | Manual | 🟢 Medium |
| Read receipts update correctly | Manual | 🟡 High |
| Pin/Star/Reaction operations | Unit | 🟢 Medium |
| Rich text formatting renders correctly | UI | 🟡 High |

### 2.3 AI (JARVIS) Module
| Test Case | Type | Priority |
|---|---|---|
| Gemini API key validation | Unit | 🔴 Critical |
| GPT API key validation | Unit | 🔴 Critical |
| Auto-mode fallback (Gemini → GPT) | Integration | 🟡 High |
| Persona mode switching | Manual | 🟢 Medium |
| @JarvisAI mention trigger in chats | Integration | 🟡 High |
| Streaming response word-by-word | Manual | 🟡 High |
| AES-256 key encryption/decryption | Security | 🔴 Critical |

### 2.4 Groups Module
| Test Case | Type | Priority |
|---|---|---|
| Group creation with valid params | Integration | 🔴 Critical |
| Member limit (max 10) enforced | Unit | 🔴 Critical |
| Group limit per user (max 5) enforced | Unit | 🔴 Critical |
| Creator cannot be removed | Unit | 🔴 Critical |
| Admin promote/demote operations | Integration | 🟡 High |
| Mutual follow requirement for invites | Unit | 🔴 Critical |
| Group deletion by creator | Integration | 🟡 High |

### 2.5 Profile Module
| Test Case | Type | Priority |
|---|---|---|
| Profile edit saves to Firestore | Integration | 🔴 Critical |
| Follow/Unfollow updates both users | Integration | 🔴 Critical |
| Private account follow request flow | Integration | 🟡 High |
| Block user hides from search/chat | Integration | 🟡 High |
| Avatar type changes persist | Unit | 🟢 Medium |

### 2.6 Feedback System
| Test Case | Type | Priority |
|---|---|---|
| Bug report saves to Firestore | Integration | 🔴 Critical |
| EmailJS sends email on submit | Integration | 🟡 High |
| Google Sheets row appended | Integration | 🟡 High |
| Form validation (empty/short fields) | Unit | 🟢 Medium |
| Auto-collected device info accuracy | Manual | 🟢 Medium |

### 2.7 Cross-Platform UX Module
| Test Case | Type | Priority |
|---|---|---|
| Desktop Keyboard Shortcuts (Enter, Shift+Enter, Esc) | Manual | 🔴 Critical |
| Loading Screen / Tips Engine rendering | UI | 🟢 Medium |
| TipOverlayWidget random trigger probability | Unit | 🟢 Medium |

---

## 3. Testing Environments

| Environment | Platform | Notes |
|---|---|---|
| **Development** | Chrome (Web) | Primary dev testing |
| **Staging** | Firebase Hosting (ai-pigeon.web.app) | Pre-release verification |
| **Production** | Firebase Hosting | Live environment |
| **Mobile** | Android Emulator | Secondary testing |
| **Desktop** | macOS | Build verification |

---

## 4. Defect Management

### Severity Levels
| Level | Description | SLA |
|---|---|---|
| **S1 — Critical** | App crash, data loss, auth failure | Fix immediately |
| **S2 — Major** | Feature broken, UI blocker | Fix within 24h |
| **S3 — Minor** | Visual glitch, non-blocking bug | Fix within 1 week |
| **S4 — Cosmetic** | Typo, alignment, color tweak | Next release |

### Bug Reporting
- In-app: Profile → Report Bug / Feedback
- Firestore: `feedback` collection
- Email: tonightgamermrjk@gmail.com
- Google Sheets: PIGEON Bug Reports spreadsheet

---

## 5. Release Criteria

Before any version release (PV-X.X):
- [ ] All S1/S2 bugs resolved
- [ ] Auth flow passes on all platforms
- [ ] Messaging real-time delivery confirmed
- [ ] AI features functional with valid keys
- [ ] No `flutter analyze` errors
- [ ] Build succeeds on Web, Android, and macOS
- [ ] Version numbers updated across all files

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Testing Plan</em>
</p>
