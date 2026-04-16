# 🤖 PIGEON™ — JARVIS AI Specification
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

### Status: ✅ Live (PV-1.5+)

---

## Architecture

JARVIS uses a **user-owned API key model**:
1. User adds their Gemini/OpenAI API keys in Settings → AI Keys
2. Keys are AES-256 encrypted and stored in `users/{userId}/apiKeys`
3. AI requests route through Cloud Functions
4. Cloud Function decrypts keys server-side and calls the AI provider
5. Response streamed back to client

---

## AI Providers

| Provider | Role | Model |
|---|---|---|
| **Google Gemini** | Primary | Gemini 1.5 Pro/Flash |
| **OpenAI GPT** | Fallback | GPT-4o |

**Auto Mode**: Gemini first → If error/timeout/quota → Fallback to OpenAI

---

## Persona Modes

| Mode | System Behavior |
|---|---|
| 💬 Casual | Friendly, conversational, uses emojis |
| 🏢 Professional | Formal, structured, business-appropriate |
| 🎨 Creative | Imaginative, expressive, artistic |
| ⚔️ Debate | Argues both sides, Socratic method |
| 📖 Storyteller | Collaborative narrative, world-building |
| 📚 Study/Quiz | Educational Q&A, generates quizzes |
| 👶 ELI5 | Simple explanations, analogies |
| ✍️ Writing Assistant | Drafts, edits, rewrites, proofreads |

---

## Key Security

| Step | Protection |
|---|---|
| Input | Masked UI (last 4 chars only) |
| Validation | Test request before saving |
| Storage | AES-256 encrypted in Firestore |
| Access | Cloud Functions decrypt server-side only |
| Delete | User can remove keys anytime |

---

## Unavailability States

| State | User Message |
|---|---|
| No keys set | "Set up JARVIS" → Settings → AI Keys |
| Both keys invalid | "Your API keys need attention" |
| Gemini quota exceeded | Auto-fallback to OpenAI |
| Both quotas exhausted | "API quotas exhausted" with links |

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · JARVIS AI Specification</em>
</p>
