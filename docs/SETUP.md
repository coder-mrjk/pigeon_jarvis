# PIGEON PV-3.0: setup and deployment

This describes the rebuilt app on the `pv2` branch. Other documents under `docs/`
describe the earlier PV-2.5 app and have not been updated.

## What is in the app

| Area | Features |
|---|---|
| Messaging | Encrypted direct and group chats, group photos, replies, reactions, edit, delete, forward, pin, polls, photos, files, voice notes, disappearing messages |
| Social | Feed, stories, notes, likes, comments, follows, private accounts, explore |
| JARVIS | Streaming chat with saved conversations, help inside chats (asks first), your own Gemini, OpenAI or OpenRouter key |
| Spaces | Communities with channels |
| Account | Email or KX ID and Google sign-in, change password, linked devices, blocking, reporting, account deletion |

## Code layout

```
lib/core      theme, shared widgets, routing
lib/data      models, repositories, encryption, providers
lib/ai        model providers and saved conversations
lib/features  one folder per screen area
```

## Before the first real run

Do these in order in the Firebase project.

1. **Delete the old test data** in Firestore. The new app cannot read the old
   document shapes.
2. **Enable sign-in methods**: Authentication, then Email/Password and Google.
3. **Deploy rules and indexes.** Until this is done, the live database still has
   its old rules.

   ```bash
   firebase deploy --only firestore:rules,firestore:indexes
   ```

4. **Android Google sign-in**: add your debug and release SHA-1 fingerprints to
   the Android app in Project settings.
5. **Change the Android signing passwords.** `android/key.properties` is no
   longer tracked, but earlier commits in this public repository still contain it.

Cloud Storage is not needed. Attachments are stored in Firestore, so the project
can stay on the free Spark plan.

## Run and build

```bash
flutter pub get
flutter run
flutter build web --release
flutter build apk --release   # needs your own android/key.properties
```

## Develop against local emulators

Needs Node and Java 21.

```bash
npm --prefix test_rules install
test_rules/node_modules/.bin/firebase emulators:start --project demo-pigeon
flutter run -d chrome --dart-define=USE_EMULATOR=true
```

A build made without `USE_EMULATOR=true` talks to the live project.

## Tests

```bash
flutter analyze --no-fatal-infos
flutter test
npm --prefix test_rules test   # security rules, on the emulator
```

## Security model and its limits

- Each account has an X25519 key pair. Chat keys are AES-256-GCM, wrapped per
  member and rotated when membership changes. The private key stays on the
  device; an optional recovery passphrase encrypts a backup.
- Public keys are handed out by the server. Compare the safety number in a chat
  to rule out substitution.
- There is **no forward secrecy**: someone who obtains a private key can read
  the stored history it unlocks.
- **Spaces, posts, stories and comments are not end-to-end encrypted.**
- AI keys stay in the device's secure storage and are sent only to the chosen
  provider. On the web, "secure storage" is weaker than on Android.

## Known gaps

- **No push notifications.** Updates arrive only while the app is open. Sending
  pushes needs a server, for example a free Cloudflare Worker holding a Firebase
  service account.
- Attachments are limited to about 880 KB, the most a Firestore document holds.
- Deleting an account leaves its comments and reactions on other people's posts,
  and its messages in groups and Spaces owned by others.
- No audio or video calls.
