# Firebase Hosting & Multi-Platform Release Guide

## 1. Live URLs & Architecture

| Surface | URL / Path | Purpose |
| --- | --- | --- |
| **Live Web App (Firebase Hosting)** | `https://cotsworth-calendar-app.web.app/` | Actual Flutter Web (`--wasm` + CanvasKit fallback) application ONLY |
| **Firebase Hosting Mirror** | `https://cotsworth-calendar-app.firebaseapp.com/` | Secondary Firebase Hosting domain |
| **Tailwind Intro Showcase (GitHub Pages)** | `https://thepunisher569.github.io/cotsworth_calendar_app/` | Public Tailwind CSS showcase (`docs/gh_pages/index.html`) linking to Firebase Hosting |
| **Release Manifest** | `https://cotsworth-calendar-app.web.app/releases/manifest.json` | Machine-readable download metadata across all 6 platforms |

`firebase.json` serves ONLY the compiled Flutter Web app from `build/web` (with `Cross-Origin-Opener-Policy: same-origin` + `Cross-Origin-Embedder-Policy: credentialless` headers for WebAssembly multithreading and SPA rewrites to `/index.html`). Meanwhile, `.github/workflows/firebase_release.yml` automatically deploys the Tailwind CSS introduction site (`docs/gh_pages/`) exclusively to **GitHub Pages** and the actual Flutter Web Wasm app exclusively to **Firebase Hosting**.

---

## 2. Local Verification & Manual Firebase Deploy

```bash
# 1. Regenerate l10n & install dependencies
flutter pub get
flutter gen-l10n

# 2. Run quality gates
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test

# 3. Build WebAssembly release for root "/" hosting
flutter build web --release --wasm --base-href "/" --dart-define-from-file=.env

# 4. Preview locally or deploy via Firebase CLI
firebase emulators:start --only hosting
firebase deploy --only hosting
```

> **Note:** For the web target to load Firebase in production builds, inject `--dart-define-from-file=.env` locally or pass `--dart-define=...` secrets in CI (`lib/firebase_options.dart` reads all values from `AppEnv`).

---

## 3. Required GitHub Repository Secrets

Configure these under **GitHub → Settings → Secrets and variables → Actions**:

| Secret | Required For |
| --- | --- |
| `FIREBASE_SERVICE_ACCOUNT` | Service account JSON used by `FirebaseExtended/action-hosting-deploy` |
| `FIREBASE_PROJECT_ID` | `cotsworth-calendar-app` |
| `FIREBASE_MESSAGING_SENDER_ID` | Web & native Firebase bootstrap |
| `FIREBASE_AUTH_DOMAIN` | `cotsworth-calendar-app.firebaseapp.com` |
| `FIREBASE_STORAGE_BUCKET` | `cotsworth-calendar-app.firebasestorage.app` |
| `FIREBASE_DATABASE_URL` | Realtime database URL (if configured) |
| `FIREBASE_WEB_API_KEY` | Firebase Web SDK API key |
| `FIREBASE_WEB_APP_ID` | Firebase Web App ID |
| `FIREBASE_WEB_MEASUREMENT_ID` | Google Analytics measurement ID |
| `FIREBASE_ANDROID_API_KEY` | Optional Android release `--dart-define` |
| `FIREBASE_ANDROID_APP_ID` | Optional Android release `--dart-define` |
| `GOOGLE_SERVICES_JSON` | Base64-encoded `android/app/google-services.json` (for Android CI APK builds) |
| `GOOGLE_SERVICE_INFO_PLIST` | Base64-encoded `GoogleService-Info.plist` (for macOS/iOS tagged releases) |
| `RECAPTCHA_ENTERPRISE_SITE_KEY` | Web App Check reCAPTCHA Enterprise site key passed to `firebase_app_check` |
| `ENV_FILE` | Optional full `.env` block used directly by `.github/workflows/android_release.yml` (`--dart-define-from-file=.env`) |

Never commit `.env`, `*service-account*.json`, signing keystores (`.jks`, `.keystore`, `.p12`), `android/key.properties`, or `GoogleService-Info.plist`.

---

## 4. Post-Migration Firebase Console Checklist

1. **Authentication → Settings → Authorized domains:**
   - Ensure `cotsworth-calendar-app.web.app` and `cotsworth-calendar-app.firebaseapp.com` are listed.
   - Remove legacy `thepunisher569.github.io` once redirect traffic settles.
2. **Firebase App Check & Fraud Protection:**
   - **Web:** Register the Web app under **reCAPTCHA Enterprise**, whitelist `cotsworth-calendar-app.web.app`, and pass `RECAPTCHA_ENTERPRISE_SITE_KEY` in `.env` / CI secrets.
   - **Android APK (GitHub Releases):** `android_release.yml` builds and publishes `build/app/outputs/flutter-apk/app-release.apk` directly to GitHub Releases. If enforcing App Check on Android, register your APK signing certificate SHA-256 in Firebase Console (or keep Android un-enforced for direct sideloaded APKs).
   - **Apple (iOS/macOS):** Enable App Attest / DeviceCheck in Firebase Console (`AppleAppAttestWithDeviceCheckFallbackProvider`).
   - **Security Rules:** Deploy `firestore.rules` and `storage.rules` (`firebase deploy --only firestore:rules,storage`).
3. **Cloud Storage CORS (`gsutil cors set`):**
   - Allow origins `https://cotsworth-calendar-app.web.app` and `https://cotsworth-calendar-app.firebaseapp.com`.
4. **GitHub Pages Source (Repository Settings → Pages):**
   - Set **Build and deployment → Source** to **GitHub Actions** so the `deploy_intro_gh_pages` job automatically publishes `docs/gh_pages/` to `https://thepunisher569.github.io/cotsworth_calendar_app/`.

---

## 5. Multi-Platform Launcher Icons

All platform launcher icons (`android`, `ios`, `macos`, `windows`, `linux`, `web` PWA & maskable icons + favicon) are generated from `assets/images/logo.png`:
- **Android:** `mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png` + adaptive `mipmap-anydpi-v26/ic_launcher.xml`
- **iOS:** Full-bleed opaque 24-bit RGB icon set in `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- **macOS:** `macos/Runner/Assets.xcassets/AppIcon.appiconset/`
- **Windows:** Multi-resolution RGBA `.ico` (`16`–`256`px) in `windows/runner/resources/app_icon.ico`
- **Linux:** `linux/runner/resources/app_icon.png`
- **Web:** `web/favicon.png`, `web/icons/Icon-{192,512}.png`, and safe-zone `web/icons/Icon-maskable-{192,512}.png`
