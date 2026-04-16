# 💬 PIGEON™ — Messaging Specification
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

### Status: ✅ Live (PV-1.0+)

---

## Message Lifecycle

```
Compose → Send → Firestore Write → Real-time Listener →
Recipient Receives → Display → Read Receipt Update
```

### Delivery States
| State | Icon | Description |
|---|---|---|
| Sending | ⏳ | Message being written to Firestore |
| Sent | ✓ | Written to Firestore successfully |
| Delivered | ✓✓ | Recipient's device received the message |
| Read | ✓✓ (blue) | Recipient opened and viewed the message |

---

## Message Types

| Type | Description |
|---|---|
| `text` | Standard user message |
| `ai` | JARVIS AI response |
| `system` | System-generated (join/leave/admin actions) |

---

## Formatting Engine

| Format | Syntax | Output |
|---|---|---|
| Bold | `*text*` | **text** |
| Italic | `_text_` | *text* |
| Strikethrough | `~text~` | ~~text~~ |
| Inline Code | `` `text` `` | `code` |
| Code Block | ` ```code``` ` | Syntax-highlighted block |
| Block Quote | `> text` | Indented quote |
| Bullet List | `- item` | • item |
| Numbered List | `1. item` | 1. item |

---

## Message Actions

| Action | Gesture | Available To |
|---|---|---|
| Reply | Swipe right / Tap Reply Icon / Long-press → Reply | All |
| React | Long-press → Emoji picker | All |
| Star | Long-press → Star | All |
| Pin | Long-press → Pin | All |
| Edit | Long-press → Edit (15-min window) | Sender only |
| Delete for Me | Long-press → Delete | All |
| Delete for Everyone | Long-press → Delete for Everyone | Sender only |
| Copy | Long-press → Copy | All |
| Forward | Long-press → Forward | All |

---

## Message Limits

| Limit | Value |
|---|---|
| Maximum character count | 10,000 |
| Edit window | 15 minutes |
| Reactions per message | Unlimited |
| Pinned messages per chat | 25 |

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Messaging Specification</em>
</p>
