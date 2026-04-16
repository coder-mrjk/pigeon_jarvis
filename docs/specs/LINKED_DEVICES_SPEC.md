# 📱 PIGEON™ — Linked Devices Specification
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

### Status: ✅ Live (PV-2.5)

---

## Overview

The Linked Devices system provides secure multi-device session management, allowing users to view, manage, and remotely terminate active sessions across all platforms.

---

## Session Data Collected

| Data | Purpose |
|---|---|
| Device Type/Model | Display in sessions list |
| Operating System/Version | Device identification |
| Platform (App/Browser) | Session context |
| Browser Name (web) | Web session identification |
| Login Method | Security tracking |
| Login Time | Session age |
| Last Active Time | Activity monitoring |

---

## Device Name Formatting

| Platform | Format | Example |
|---|---|---|
| Android App | `[Model] (Android [Version]) – App` | `Poco X5 (Android 14) – App` |
| Android Browser | `Android [Version] (Browser)` | `Android 14 (Chrome)` |
| macOS App | `[Device] (macOS [Version]) – App` | `MacBook Air M1 (macOS 14) – App` |
| macOS Browser | `macOS [Version] (Browser)` | `macOS 14 (Safari)` |
| Web | `[OS] (Browser)` | `Windows 11 (Chrome)` |

---

## Features

- ✅ View all active sessions
- ✅ Current device badge ("This Device")
- ✅ Remote logout (kick) any device
- ✅ Confirmation dialog before kick
- ✅ Real-time session list updates
- ✅ Automatic session cleanup on logout
- ✅ 30-day session expiry for inactive sessions

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Linked Devices Specification</em>
</p>
