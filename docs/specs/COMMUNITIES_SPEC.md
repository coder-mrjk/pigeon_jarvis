# 🏘️ PIGEON™ — Communities Specification
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

### Status: 🚧 Coming Soon (PV-3.0 Carrier)

---

## 1. System Structure

The community system consists of three layers:
1. **Private Chats** — Independent 1:1 messaging (unaffected by groups/communities)
2. **Group Chats** — Standard multi-user chat (max 10 members, 5 per user)
3. **Communities** — Parent containers with members + nested groups (max 15 members, 2 per user)

> ⚠️ Group/Community chats must NEVER interfere with 1:1 chats.

---

## 2. Global Limits

| Entity | Limit |
|---|---|
| Groups per user | Max 5 |
| Members per group | Max 10 |
| Communities per user | Max 2 |
| Members per community | Max 15 |
| Nested groups per community | Max 5 |
| Admins per community | Max 5 |
| Creator per community | Exactly 1 |

---

## 3. Community Creation Flow

**Step 1**: Community Name, Description (25 words max), Avatar
**Step 2**: Select members from mutually-followed friends (max 15)
**Step 3**: Invitations sent → Users must accept to join
**Auto**: "General" group automatically created with all accepted members

---

## 4. Role Permissions

| Action | Creator | Admin | Member |
|---|---|---|---|
| Edit community info | ✅ | ✅ | ❌ |
| Add/remove members | ✅ | ✅ | ❌ |
| Create nested groups | ✅ | ✅ | ❌ |
| Assign admins | ✅ | ❌ | ❌ |
| Join any group instantly | ✅ | ❌ | ❌ |
| Request to join group | — | ✅ | ✅ |
| Approve join requests | ✅ | ❌ | ❌ |

---

## 5. Nested Group Join Control

- **Creator**: Can join ANY nested group instantly (no approval needed)
- **Admin**: Must request → Creator approves/rejects
- **Member**: Must request → Creator approves/rejects
- Creator is the **single gatekeeper** for all nested group access

---

## 6. Membership Rules

| Action | Allowed |
|---|---|
| Leave General group only | ❌ |
| Leave a nested group | ✅ |
| Leave entire community | ✅ (removes from all groups) |

---

## 7. Public vs Private Communities

- **Public**: Visible in search, anyone can join instantly
- **Private**: Visible in search, requires Creator/Admin approval to join

---

> 📋 *These limits will increase in future updates. This specification will be updated with each version.*

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Communities Specification</em>
</p>
