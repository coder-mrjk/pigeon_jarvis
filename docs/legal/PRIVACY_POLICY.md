# 🔒 PIGEON™ — Privacy Policy
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

### Effective Date: January 26, 2026 | Last Updated: April 15, 2026
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S.

---

## 1. Introduction

Welcome to **PIGEON™** ("the App", "we", "our", "us"). This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our cross-platform social messaging application.

PIGEON™ is developed, owned, and maintained by **Jaikarthick T. S.** ("the Creator", "the Owner"), based in **India**.

We are committed to protecting your privacy and ensuring the security of your personal data. Please read this policy carefully. By using PIGEON™, you agree to the collection and use of information in accordance with this policy.

---

## 2. Information We Collect

### 2.1 Information You Provide Directly

| Data Type | Purpose | Required |
|---|---|---|
| **Email Address** | Account registration and authentication | ✅ Required |
| **Display Name** | Profile identity in the app | ✅ Required |
| **Username** (@handle) | Unique identifier for your account | ✅ Required |
| **Profile Bio** | Self-description on your profile | ❌ Optional |
| **Profile Avatar** | Visual representation (emoji, initials, color) | ❌ Optional |
| **Location** | Display on profile (city/region) | ❌ Optional |
| **Website/Links** | External links on your profile | ❌ Optional |
| **Social Media Links** | GitHub, Twitter, LinkedIn links | ❌ Optional |
| **Messages** | Text messages sent in chats and groups | ✅ Required for service |
| **AI API Keys** | Your Gemini and OpenAI API keys | ❌ Optional |

### 2.2 Information Collected Automatically

| Data Type | Purpose | Storage |
|---|---|---|
| **Device Information** | Session management, linked devices | Firebase Firestore |
| **Login Method** | Authentication tracking | Firebase Auth |
| **Online Status** | Presence indicators | Firebase Firestore |
| **Last Seen Timestamp** | Activity tracking | Firebase Firestore |
| **App Version** | Compatibility and support | Local |
| **Platform/OS** | Cross-platform experience | Firebase Firestore |

### 2.3 Information We Do NOT Collect

We explicitly **do not** collect:
- ❌ Phone numbers (not required for registration)
- ❌ Contacts/address book data
- ❌ Location data (GPS, IP-based geolocation)
- ❌ Browsing history or app usage analytics
- ❌ Advertising identifiers
- ❌ Biometric data
- ❌ Payment or financial information
- ❌ Health or fitness data

---

## 3. How We Use Your Information

| Purpose | Legal Basis |
|---|---|
| Account creation and authentication | Contractual necessity |
| Delivering messaging services | Contractual necessity |
| Displaying your profile to other users | Legitimate interest |
| Session management (linked devices) | Security / Legitimate interest |
| Push notifications | User consent |
| JARVIS AI functionality (using your own API keys) | User consent |
| Improving app performance and stability | Legitimate interest |
| Enforcing Terms of Service | Legal obligation |

---

## 4. AI API Key Privacy

PIGEON™ uses a **user-owned API key model** for JARVIS AI:

- 🔐 **Your API keys are AES-256 encrypted** before storage in Firebase Firestore
- 🔐 Keys are stored **only** under your user account (`users/{userId}/apiKeys`)
- 🔐 Keys are **never** logged, transmitted in plain text, or shared with any third party
- 🔐 Keys are **never** read or accessed by the platform owner or any staff
- 🔐 AI requests are proxied through Cloud Functions that decrypt keys server-side only
- 🔐 You can delete your API keys at any time from Settings → AI Keys
- 🔐 Only the last 4 characters are displayed for verification purposes

**PIGEON™ bears zero responsibility for API usage charges incurred through your personal API keys.** You are solely responsible for managing your API quotas and billing with Google and OpenAI.

---

## 5. Data Storage and Security

### 5.1 Where Data Is Stored

| Data | Storage Location | Provider |
|---|---|---|
| Account data | Cloud Firestore | Google Cloud (Firebase) |
| Authentication credentials | Firebase Authentication | Google Cloud |
| Session data | Cloud Firestore | Google Cloud (Firebase) |
| AI API keys (encrypted) | Cloud Firestore | Google Cloud (Firebase) |
| Push notification tokens | Firebase Cloud Messaging | Google Cloud |
| Messages | Cloud Firestore | Google Cloud (Firebase) |

All data is stored on **Google Cloud Platform** servers, subject to Google's infrastructure security certifications (SOC 1/2/3, ISO 27001, ISO 27017, ISO 27018).

### 5.2 Security Measures

- AES-256 encryption for sensitive data (API keys)
- Firebase Security Rules enforcing per-user data isolation
- Firebase Authentication with session token management
- Secure session tracking with remote logout capability
- Rate limiting on Cloud Functions to prevent abuse
- HTTPS/TLS encryption for all data in transit

---

## 6. Data Sharing and Disclosure

### 6.1 We Do NOT Sell Your Data

**PIGEON™ does not sell, rent, lease, or trade your personal data to any third party.** Period.

### 6.2 We Do NOT Show Advertisements

PIGEON™ is **ad-free**. We do not use your data for advertising, profiling, or behavioral targeting.

### 6.3 Third-Party Services

PIGEON™ integrates with the following third-party services:

| Service | Provider | Data Shared | Purpose |
|---|---|---|---|
| Firebase Auth | Google LLC | Email, auth tokens | Authentication |
| Cloud Firestore | Google LLC | App data | Database |
| Firebase Cloud Messaging | Google LLC | Device tokens | Push notifications |
| Google Sign-In | Google LLC | Google account info | OAuth login |
| Gemini API | Google DeepMind | Prompts (via user's key) | AI assistant |
| OpenAI API | OpenAI Inc. | Prompts (via user's key) | AI assistant fallback |
| Google Fonts | Google LLC | Font requests | Typography |

These services operate under their own privacy policies. We encourage you to review them.

### 6.4 Legal Requirements

We may disclose your information if required by law, judicial process, or government request, in accordance with applicable Indian law.

---

## 7. Your Rights

### 7.1 Under India's Digital Personal Data Protection Act (DPDPA) 2023

As a user in India, you have the right to:
- **Access** your personal data stored by PIGEON™
- **Correct** inaccurate or incomplete data
- **Delete** your account and all associated data
- **Withdraw consent** for optional data processing
- **Nominate** a representative to exercise your rights
- **File a grievance** with the Data Protection Board of India

### 7.2 Under GDPR (for EU Users)

If you are located in the European Economic Area, you additionally have rights to:
- Data portability
- Restriction of processing
- Object to processing
- Lodge a complaint with your local supervisory authority

### 7.3 How to Exercise Your Rights

- **In-App**: Settings → Account → Data & Privacy
- **Account Deletion**: Settings → Account → Delete Account (permanent, with confirmation)
- **Data Export**: Settings → Account → Export My Data
- **Email**: tonightgamermrjk@gmail.com

---

## 8. Data Retention

| Data Type | Retention Period |
|---|---|
| Account data | Until account deletion |
| Messages | Until deleted by user or chat cleared |
| Session data | Until logout or 30-day expiry |
| AI API keys | Until deleted by user |
| AI conversation history | Until deleted by user |
| Notification logs | 90 days rolling |

When you delete your account, all associated data is permanently removed from Firebase within 30 days.

---

## 9. Children's Privacy

PIGEON™ is not intended for children under the age of **13** (or the minimum digital age of consent in your jurisdiction). We do not knowingly collect data from children. If we become aware that a child has provided personal data, we will delete it promptly.

---

## 10. Cookies and Tracking

PIGEON™ (web version) uses only **essential cookies** required for authentication and session management. We do not use:
- ❌ Analytics cookies
- ❌ Advertising cookies
- ❌ Third-party tracking cookies
- ❌ Pixel trackers
- ❌ Fingerprinting technologies

---

## 11. Changes to This Policy

We may update this Privacy Policy from time to time. When we do:
- The "Last Updated" date at the top will be revised
- Significant changes will be notified via in-app notification
- Continued use of the app after changes constitutes acceptance

---

## 12. Contact Information

For privacy-related inquiries, concerns, or to exercise your data rights:

| Channel | Contact |
|---|---|
| **Email** | tonightgamermrjk@gmail.com |
| **In-App** | Settings → Help & Support → Privacy |
| **Response Time** | Within 48 hours |

### Grievance Officer (DPDPA 2023)

As required under India's Digital Personal Data Protection Act, 2023:

**Grievance Officer**: Jaikarthick T. S.
**Email**: tonightgamermrjk@gmail.com
**Response Time**: Within 72 hours

---

## 13. Governing Law

This Privacy Policy is governed by the laws of **India**, including the Information Technology Act, 2000, the Information Technology (Reasonable Security Practices and Procedures and Sensitive Personal Data or Information) Rules, 2011, and the Digital Personal Data Protection Act, 2023.

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Privacy Policy</em>
</p>
