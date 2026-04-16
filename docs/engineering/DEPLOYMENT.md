# 🚢 PIGEON™ — Deployment Guide
### Version PV-2.5 Fantail · © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

### Build, Deploy & Release Process
### © 2025–2026 Jaikarthick T. S. | KarthiX Labs

---

## 1. Build Environments

| Target | Command | Output |
|---|---|---|
| **Web (Chrome)** | `flutter build web --release` | `build/web/` |
| **Android APK** | `flutter build apk --release` | `build/app/outputs/flutter-apk/` |
| **Android Bundle** | `flutter build appbundle` | `build/app/outputs/bundle/` |
| **macOS** | `flutter build macos --release` | `build/macos/` |
| **iOS** | `flutter build ios --release` | `build/ios/` |

---

## 2. Firebase Hosting Deployment (Web)

### Prerequisites
```bash
npm install -g firebase-tools
firebase login
```

### Build & Deploy
```bash
# 1. Build the web release
flutter build web --release

# 2. Deploy to Firebase Hosting
firebase deploy --only hosting
```

### Configuration
- **Project ID**: (configured in `.firebaserc`)
- **Hosting Site**: `ai-pigeon.web.app`
- **Public directory**: `build/web`
- **SPA rewrite**: All URLs → `index.html`

### `firebase.json`
```json
{
  "hosting": {
    "public": "build/web",
    "ignore": ["firebase.json", "**/.*", "**/node_modules/**"],
    "rewrites": [
      { "source": "**", "destination": "/index.html" }
    ],
    "headers": [
      {
        "source": "**/*.@(js|css|png|jpg|gif|svg|ico|woff2)",
        "headers": [
          { "key": "Cache-Control", "value": "max-age=31536000, immutable" }
        ]
      }
    ]
  }
}
```

---

## 3. Android Release

### Signing
1. Generate keystore (one-time):
```bash
keytool -genkey -v -keystore ~/pigeon-release-key.jks \
  -keyalias pigeon -keyalg RSA -keysize 2048 -validity 10000
```

2. Create `android/key.properties`:
```properties
storePassword=<password>
keyPassword=<password>
keyAlias=pigeon
storeFile=/Users/karthi/pigeon-release-key.jks
```

3. Build:
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### Bundle ID
- **Package**: `com.karthi.pigeon`

---

## 4. Pre-Deployment Checklist

### Code Quality
- [ ] `flutter analyze` — 0 errors
- [ ] All import paths correct
- [ ] No hardcoded debug URLs/keys
- [ ] Version number updated in:
  - `pubspec.yaml`
  - `about_screen.dart`
  - `help_screen.dart`
  - `feedback_screen.dart`
  - `welcome_booklet_screen.dart`
  - All documentation

### Firebase
- [ ] Firestore Security Rules deployed
- [ ] Firebase Auth providers enabled
- [ ] Firestore indexes created (if needed)

### Assets
- [ ] All logo/icon assets present in `assets/images/`
- [ ] App icon generated for all platforms
- [ ] Splash screen configured

### Legal
- [ ] Privacy Policy URL accessible
- [ ] Terms of Service URL accessible
- [ ] Copyright year current

---

## 5. Version Management

### Naming Convention
```
PV-{major}.{minor} "{codename}"
```

| Version | Codename | Date |
|---|---|---|
| PV-1.0 | Homing | Jan 2026 |
| PV-1.5 | Jacobin | Feb 2026 |
| PV-2.0 | Tumbler | Mar 2026 |
| PV-2.5 | Fantail | Apr 15, 2026 |
| PV-3.0 | Carrier | TBD |

### Update Process
1. Update version in `pubspec.yaml`
2. Update all `_version` constants in Dart files
3. Update `CHANGELOG.md` and `RELEASE_NOTES.md`
4. Tag the git commit: `git tag -a pv-2.5 -m "PV-2.5 Fantail release"`
5. Build and deploy

---

## 6. Rollback Plan

If a critical bug is found in production:

1. Revert to last known good commit
2. Rebuild: `flutter build web --release`
3. Deploy: `firebase deploy --only hosting`
4. Notify users via in-app notification
5. File incident report in `feedback` collection

---

## 7. Monitoring

| Metric | Tool | Notes |
|---|---|---|
| **Hosting uptime** | Firebase Console | Auto-managed |
| **Auth failures** | Firebase Auth logs | Check daily |
| **Firestore usage** | Firebase Console | Monitor read/write ops |
| **User feedback** | Firestore `feedback` collection + Google Sheet | Check daily |
| **Error reports** | Browser console + in-app reports | Review weekly |

---

<p align="center">
  <strong>© 2025–2026 Jaikarthick T. S. | KarthiX Labs</strong><br/>
  <em>PIGEON™ PV-2.5 Fantail · Deployment Guide</em>
</p>
