# 📋 PIGEON™ — Software Requirements Specification
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

### IEEE 830 Standard Compliance
### Version PV-2.5 Fantail
### © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

## 1. Introduction

### 1.1 Purpose
This Software Requirements Specification defines the functional and non-functional requirements for PIGEON™, an AI-powered private messaging platform. It serves as the primary agreement between the developer and stakeholders regarding what the system shall do.

### 1.2 Scope
PIGEON is a cross-platform (Web, Android, iOS, macOS) social messaging application featuring:
- Real-time 1:1 and group messaging
- AI assistant (JARVIS) with user-owned API keys
- Social features (follow, block, profile management)
- Community/group management with role-based access
- Multi-device session management

### 1.3 Definitions
| Term | Definition |
|---|---|
| **PIGEON** | Product name — AI-First Social Messaging Super-App |
| **JARVIS** | AI assistant system (Just A Really Very Intelligent System) |
| **BYOK** | Bring Your Own Key — user-provided API keys |
| **PV** | Pigeon Version — version naming scheme |
| **Glass Design** | PIGEON's glassmorphism-based UI design system |

### 1.4 References
- PRD: `docs/product/PRD.md`
- MRD: `docs/product/MRD.md`
- Architecture: `docs/engineering/ARCHITECTURE.md`
- Database Schema: `docs/engineering/DATABASE_SCHEMA.md`

---

## 2. Overall Description

### 2.1 Product Perspective
PIGEON is a standalone application that integrates with:
- **Firebase** (Auth, Firestore, Hosting)
- **Google Gemini API** (AI features)
- **OpenAI GPT API** (AI features — fallback)
- **EmailJS** (Bug report notifications)
- **Google Sheets API** (Bug report logging)

### 2.2 Product Functions
| ID | Function | Priority |
|---|---|---|
| F-001 | User Authentication (Email + Google) | 🔴 Critical |
| F-002 | Real-time messaging (1:1) | 🔴 Critical |
| F-003 | Group messaging (up to 10 members) | 🔴 Critical |
| F-004 | AI Assistant (JARVIS) | 🔴 Critical |
| F-005 | User profiles & social graph | 🔴 Critical |
| F-006 | Message operations (edit, delete, pin, star, react) | 🟡 High |
| F-007 | Multi-device session management | 🟡 High |
| F-008 | Privacy controls (visibility, block, report) | 🟡 High |
| F-009 | Notification system | 🟡 High |
| F-010 | Search (users, messages) | 🟢 Medium |
| F-011 | In-app guide & onboarding | 🟢 Medium |
| F-012 | Bug reporting (triple-save) | 🟢 Medium |
| F-013 | Theme system (Light/Dark/AMOLED) | 🟢 Medium |
| F-014 | Communities (Under Development) | 🔵 Future |
| F-015 | Media storage (Under Development) | 🔵 Future |

### 2.3 User Classes
| User Type | Description |
|---|---|
| **End User** | Regular PIGEON user — chats, groups, AI |
| **Group Creator** | Creates/manages groups with full admin rights |
| **Group Admin** | Promoted by creator — can moderate |
| **Developer** | Receives bug reports, maintains the app |

### 2.4 Operating Environment
- **Frontend**: Flutter 3.x (Dart)
- **Backend**: Firebase (Firestore, Auth)
- **Hosting**: Firebase Hosting
- **Platforms**: Web (Chrome/Firefox/Safari), Android 8+, iOS 14+, macOS

### 2.5 Constraints
- Single developer project (Jaikarthick T. S., 14)
- No dedicated backend server — serverless architecture
- AI features require user-provided API keys
- Free tier Firebase limits apply

---

## 3. Functional Requirements

### 3.1 Authentication (FR-AUTH)
| ID | Requirement | Status |
|---|---|---|
| FR-AUTH-01 | System shall support email/password registration | ✅ |
| FR-AUTH-02 | System shall support Google OAuth sign-in | ✅ |
| FR-AUTH-03 | System shall validate unique username during onboarding | ✅ |
| FR-AUTH-04 | System shall validate unique display name | ✅ |
| FR-AUTH-05 | System shall support password reset via email | ✅ |
| FR-AUTH-06 | System shall show welcome booklet for first-time users | ✅ |

### 3.2 Messaging (FR-MSG)
| ID | Requirement | Status |
|---|---|---|
| FR-MSG-01 | System shall deliver messages in real-time | ✅ |
| FR-MSG-02 | System shall show typing indicators | ✅ |
| FR-MSG-03 | System shall show read receipts | ✅ |
| FR-MSG-04 | System shall support message editing (within 15 min) | ✅ |
| FR-MSG-05 | System shall support message deletion | ✅ |
| FR-MSG-06 | System shall support message pinning (max 25/chat) | ✅ |
| FR-MSG-07 | System shall support message starring | ✅ |
| FR-MSG-08 | System shall support emoji reactions | ✅ |
| FR-MSG-09 | System shall support rich text formatting | ✅ |
| FR-MSG-10 | System shall support reply-to-message | ✅ |

### 3.3 AI Assistant (FR-AI)
| ID | Requirement | Status |
|---|---|---|
| FR-AI-01 | System shall support Google Gemini API | ✅ |
| FR-AI-02 | System shall support OpenAI GPT API | ✅ |
| FR-AI-03 | System shall encrypt API keys with AES-256 | ✅ |
| FR-AI-04 | System shall support 8 persona modes | ✅ |
| FR-AI-05 | System shall support @JarvisAI mention in chats | ✅ |
| FR-AI-06 | System shall stream AI responses word-by-word | ✅ |
| FR-AI-07 | System shall auto-fallback (Gemini → GPT) | ✅ |

### 3.4 Groups (FR-GRP)
| ID | Requirement | Status |
|---|---|---|
| FR-GRP-01 | System shall support group creation (max 5/user) | ✅ |
| FR-GRP-02 | System shall enforce member limit (max 10) | ✅ |
| FR-GRP-03 | System shall support Creator/Admin/Member roles | ✅ |
| FR-GRP-04 | System shall require mutual follow for invites | ✅ |
| FR-GRP-05 | System shall prevent creator removal | ✅ |
| FR-GRP-06 | System shall support group deletion by creator | ✅ |

### 3.5 Profile & Social (FR-PRF)
| ID | Requirement | Status |
|---|---|---|
| FR-PRF-01 | System shall support profile editing | ✅ |
| FR-PRF-02 | System shall support follow/unfollow | ✅ |
| FR-PRF-03 | System shall enforce private account follow requests | ✅ |
| FR-PRF-04 | System shall support user blocking | ✅ |
| FR-PRF-05 | System shall display follower/following counts | ✅ |

---

## 4. Non-Functional Requirements

### 4.1 Performance (NFR-PERF)
| ID | Requirement | Target |
|---|---|---|
| NFR-PERF-01 | Message delivery latency | < 500ms |
| NFR-PERF-02 | App initial load time (web) | < 3s |
| NFR-PERF-03 | AI response first-token | < 2s |
| NFR-PERF-04 | Screen transition animations | 60 FPS |

### 4.2 Security (NFR-SEC)
| ID | Requirement | Target |
|---|---|---|
| NFR-SEC-01 | API key encryption | AES-256 |
| NFR-SEC-02 | Data in transit | SSL/TLS |
| NFR-SEC-03 | Authentication | Firebase Auth |
| NFR-SEC-04 | Authorization | Firestore Security Rules |
| NFR-SEC-05 | Session management | Linked Devices with remote logout |

### 4.3 Usability (NFR-USE)
| ID | Requirement | Target |
|---|---|---|
| NFR-USE-01 | First-time user onboarding | Welcome booklet + 4-step wizard |
| NFR-USE-02 | Theme options | Light / Dark / AMOLED |
| NFR-USE-03 | In-app help | User Guide + Help Center |
| NFR-USE-04 | Accessibility | Material 3 compliance |
| NFR-USE-05 | Desktop Keyboard Shortcuts | Enter/Shift+Enter/Esc |
| NFR-USE-06 | Dynamic Engagements | Tips engine (~33% appearance chance) |
| NFR-USE-07 | Advanced Gestures | Swipe-to-reply / Quick-reply icons |

### 4.4 Reliability (NFR-REL)
| ID | Requirement | Target |
|---|---|---|
| NFR-REL-01 | Uptime (Firebase Hosting) | 99.95% |
| NFR-REL-02 | Data durability (Firestore) | 99.999% |
| NFR-REL-03 | Graceful error handling | All screens |

---

## 5. Traceability Matrix

| Requirement | PRD Section | Test Case | Screen |
|---|---|---|---|
| FR-AUTH-01 | 3.1 | TC-AUTH-01 | `register_screen.dart` |
| FR-AUTH-06 | 3.1 | TC-AUTH-06 | `welcome_booklet_screen.dart` |
| FR-MSG-01 | 3.2 | TC-MSG-01 | `chat_screen.dart` |
| FR-AI-01 | 3.3 | TC-AI-01 | `ai_home_screen.dart` |
| FR-GRP-01 | 3.4 | TC-GRP-01 | `create_group_wizard.dart` |
| FR-PRF-01 | 3.5 | TC-PRF-01 | `edit_profile_screen.dart` |

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Software Requirements Specification</em>
</p>
