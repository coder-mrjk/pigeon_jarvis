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
| Account | KX, Google and email sign-in (connect them under Settings, Sign-in methods), change password, linked devices, blocking, reporting, account deletion |

## Code layout

```
lib/core      theme, shared widgets, routing
lib/data      models, repositories, encryption, providers
lib/ai        model providers and saved conversations
lib/features  one folder per screen area
kx-helper     the small Vercel function that KX sign-in needs
test_rules    tests for the Firestore rules
```

## Get the code

You need Git, Flutter 3.47 or newer, Node 22 and Chrome. The emulator tests also
need Java 21.

```bash
git clone -b pv2 https://github.com/coder-mrjk/pigeon_jarvis.git
cd pigeon_jarvis
flutter pub get
```

The `-b pv2` matters: the default branch, `main`, still has the old app.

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

6. **Set up the KX helper** (next section), if you want KX sign-in.

Cloud Storage is not needed. Attachments are stored in Firestore, so the project
can stay on the free Spark plan.

## KX sign-in

Firebase cannot check a KX sign-in by itself. The function in `kx-helper/` does:
it verifies the KX token and returns a Firebase one. It runs on Vercel's free plan,
and one helper serves both the website and the phone app.

1. In Firebase, open Project settings, Service accounts, and generate a new
   private key. **It controls the whole project.** Paste it only into Vercel, then
   delete the file. Never put it in Git, the app or a chat.
2. Deploy the helper. `vercel` asks a few questions; the defaults are fine.

   ```bash
   cd kx-helper
   npx vercel
   ```

3. In the Vercel project, open Settings, Environment Variables, and add:

   | Name | Value |
   |---|---|
   | `KX_CLIENT_ID` | the website and phone client IDs, separated by a comma |
   | `FIREBASE_SERVICE_ACCOUNT` | everything in the downloaded JSON file |

4. Deploy again so that it reads them.

   ```bash
   npx vercel --prod
   ```

5. Open `https://pigeon-kx.vercel.app/api/kx-login` in a browser. Error 405 is
   right: the helper runs and only answers the app. Error 500 means that a
   setting is missing or wrong; the project's Logs page on Vercel says which.

The app already uses that address. For another one, change `kxHelperUrl` in
`lib/data/kx_auth.dart`, or add `--dart-define=KX_HELPER_URL=...` to a build.
Say no when Vercel offers to connect the Git repository: it would deploy `main`,
which has no helper.

KX accepts only these return addresses, so run the web app on port 5050:
`http://localhost:5050/callback`, `https://ai-pigeon.web.app/callback`,
`https://ai-pigeon.firebaseapp.com/callback` and
`com.karthixlabs.pigeon://oauth/callback`.

An account is never joined to a KX ID because the email matches. The person must
first sign in to the existing account.

## Run and build

```bash
flutter run -d chrome --web-port 5050
flutter build web --release
firebase deploy --only hosting   # puts the built website live
flutter build apk --release   # needs your own android/key.properties
```

If the hosting upload times out on a slow connection, send one file at a time
(Windows Command Prompt; use `export` instead of `set` on Mac and Linux), and run
the deploy again if it still stops. Finished files are not sent twice.

```bat
set FIREBASE_HOSTING_UPLOAD_CONCURRENCY=1
firebase deploy --only hosting
```

`firebase.json` leaves out `canvaskit/`, because a normal release build loads it
from Google. A build made with `--no-web-resources-cdn` needs that line removed.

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
npm --prefix test_rules install
npm --prefix test_rules test   # security rules, on the emulator
npm --prefix kx-helper install
npm --prefix kx-helper test    # KX helper, on the emulator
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
