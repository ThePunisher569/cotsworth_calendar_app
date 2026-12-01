# Firebase Hosting & Multi-Platform Release Guide

## 1. Live URLs & Architecture

| Surface | URL / Path | Purpose |
| --- | --- | --- |
| **Live Web App (Primary)** | `https://cotsworth-calendar-app.web.app/` | Flutter Web (`--wasm` + CanvasKit fallback) served from root `/` |
| **Firebase Hosting Mirror** | `https://cotsworth-calendar-app.firebaseapp.com/` | Secondary Firebase Hosting domain |
| **Tailwind Intro Showcase** | `https://cotsworth-calendar-app.web.app/intro.html` | Public overview, use cases, audience, benefits & download links |
| **Release Manifest** | `https://cotsworth-calendar-app.web.app/releases/manifest.json` | Machine-readable download metadata across all 6 platforms |
| **Legacy GH Pages Redirect** | `docs/legacy_gh_pages_redirect/index.html` | Graceful Tailwind transition & auto-redirect page for `gh-pages` |

`firebase.json` serves static assets directly first (`intro.html`, `releases/manifest.json`, `icons/*`) before applying the SPA catch-all rewrite to `/index.html`, and attaches `Cross-Origin-Opener-Policy: same-origin` + `Cross-Origin-Embedder-Policy: credentialless` headers for WebAssembly multithreading.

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
| `GOOGLE_SERVICES_JSON` | Base64-encoded `android/app/google-services.json` (for tagged releases) |
| `GOOGLE_SERVICE_INFO_PLIST` | Base64-encoded `GoogleService-Info.plist` (for macOS/iOS tagged releases) |

Never commit `.env`, `*service-account*.json`, signing keystores (`.jks`, `.keystore`, `.p12`), `android/key.properties`, or `GoogleService-Info.plist`.

---

## 4. Post-Migration Firebase Console Checklist

1. **Authentication → Settings → Authorized domains:**
   - Ensure `cotsworth-calendar-app.web.app` and `cotsworth-calendar-app.firebaseapp.com` are listed.
   - Remove legacy `thepunisher569.github.io` once redirect traffic settles.
2. **Firebase App Check:**
   - Register the Web app under **reCAPTCHA Enterprise** and whitelist `cotsworth-calendar-app.web.app`.
3. **Cloud Storage CORS (`gsutil cors set`):**
   - Allow origins `https://cotsworth-calendar-app.web.app` and `https://cotsworth-calendar-app.firebaseapp.com`.
4. **Legacy GitHub Pages Redirect (`gh-pages` branch):**
   - Publish `docs/legacy_gh_pages_redirect/index.html` as the root of your `gh-pages` branch so old bookmarks smoothly showcase and redirect to `https://cotsworth-calendar-app.web.app/`.

---

## 5. Multi-Platform Launcher Icons

All platform launcher icons (`android`, `ios`, `macos`, `windows`, `linux`, `web` PWA & maskable icons + favicon) are generated from `assets/images/logo.png`:
- **Android:** `mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png` + adaptive `mipmap-anydpi-v26/ic_launcher.xml`
- **iOS:** Full-bleed opaque 24-bit RGB icon set in `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- **macOS:** `macos/Runner/Assets.xcassets/AppIcon.appiconset/`
- **Windows:** Multi-resolution RGBA `.ico` (`16`–`256`px) in `windows/runner/resources/app_icon.ico`
- **Linux:** `linux/runner/resources/app_icon.png`
- **Web:** `web/favicon.png`, `web/icons/Icon-{192,512}.png`, and safe-zone `web/icons/Icon-maskable-{192,512}.png`
