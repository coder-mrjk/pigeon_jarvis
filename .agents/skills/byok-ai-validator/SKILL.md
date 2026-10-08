---
name: byok-ai-validator
description: Protocol for validating Google AI Studio and OpenAI API keys securely without exposure
---

# BYOK AI Validator Playbook

## Purpose
Enforces client-side Bring-Your-Own-Key integrity, ensuring that:
1. No keys are ever written to git, hardcoded, or transmitted to any external telemetry.
2. Google AI Studio keys connect to `generativelanguage.googleapis.com` directly.
3. Offline Intelligent Simulation is seamlessly activated if keys are absent or network is restricted.

## Workflow

1. Check for key format:
   - Google AI Studio keys typically begin with `AIzaSy`.
   - OpenAI keys typically begin with `sk-`.
2. Secure storage via `SharedPreferences` on client device.
3. Test connectivity with a lightweight ping request (`countTokens` or 1-word prompt) to avoid quota burn.
