# AstroVeda — Open-Source Vedic Astrology Mobile & Web App (Android, iOS & Web)

[![License: MIT](https://img.shields.io/badge/License-MIT-FBBF24.svg)](LICENSE)
[![Built with Flutter](https://img.shields.io/badge/Flutter-Android%20%7C%20iOS%20%7C%20Web-38BDF8.svg)](https://flutter.dev)
[![ApiClay Astrology API](https://img.shields.io/badge/ApiClay-40%20Vedic%20Endpoints-6366F1.svg)](https://apiclay.com/api/astrology)
[![MCP Ready](https://img.shields.io/badge/ApiClay%20MCP-Antigravity%20%7C%20Claude%20%7C%20ChatGPT-4ADE80.svg)](https://apiclay.com/solutions/mcp-server)
[![Zero Backend](https://img.shields.io/badge/Backend-Zero%20Server%20Required-10B981.svg)](https://pub.dev/packages/apiclay)
[![YouTube Demo](https://img.shields.io/badge/YouTube-Build%20Walkthrough%20%26%20Demo-EF4444.svg?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=8X-SQXnJnMM)

Build and launch your own **open-source Vedic Astrology, Kundli, Horoscope, Numerology, Matchmaking, Lal Kitab, Vastu Shastra, AI Astrologer & Ayurveda Wellness** app across **Android, iOS, and Web** from a single **Flutter** codebase — powered by the **[ApiClay Astrology API](https://apiclay.com/api/astrology)** (`40` live endpoints) and the official **[`apiclay`](https://pub.dev/packages/apiclay)** Dart SDK, **with zero backend server and zero secret API keys inside your app**.

> **Build for any platform:** This open-source repository ships a single **Flutter** codebase targeting **Android (APK / Play Store AAB), iOS (App Store IPA), and Web (Progressive Web App / Static Hosting)**. Prefer another stack? Connect **ApiClay MCP** (`https://api.apiclay.com/v1/mcp`) once and let Antigravity, Claude Code, or ChatGPT auto-wire **Flutter**, **Native iOS (Swift)**, **Native Android (Kotlin)**, **React Native / Expo**, **Capacitor / Ionic**, or **Web (Next.js / React / Vue)**.

---

## Watch How It Was Built — Video Demos & Walkthrough Instructions

Watch step-by-step how AstroVeda was built with **1 ApiClay API Key + ApiClay MCP + AI** — zero backend server and zero secret API keys in the app:

| Full Step-by-Step Build & Live App Demo (4:39) | Quick-Start Build Demo in Under 5 Minutes (2:46) |
| :---: | :---: |
| [![Build a FREE Open Source Astrology & Kundli App with AI + ApiClay MCP (Android, iOS, Web)](https://i.ytimg.com/vi/8X-SQXnJnMM/maxresdefault.jpg)](https://www.youtube.com/watch?v=8X-SQXnJnMM) | [![Build an Astrology & Kundli App in Less Than 5 Minutes (Android, iOS, Web) with AI + ApiClay MCP](https://i.ytimg.com/vi/otoB-9Mj9PQ/maxresdefault.jpg)](https://www.youtube.com/watch?v=otoB-9Mj9PQ) |
| [**▶ Watch Full Build Walkthrough & Demo**](https://www.youtube.com/watch?v=8X-SQXnJnMM)<br><sub>Create 1 API key → connect ApiClay MCP (Claude Code, Cursor, Antigravity & ChatGPT) → prompt AI → auto-create Client Apps & tour the live app.</sub> | [**▶ Watch Under-5-Minute Build Demo**](https://www.youtube.com/watch?v=otoB-9Mj9PQ)<br><sub>Fast real-time walkthrough of ApiClay MCP tool calls, official SDKs, automated tests & live Kundli, Lo Shu Grid & Hindi AI Astrologer demo.</sub> |

---

## App Screenshots (Live ApiClay Data · Android, iOS & Web)

| My Today — Live Cosmic Dashboard & Active Dasha | Birth Kundli — North & South Indian + 12 Planets |
| :---: | :---: |
| ![AstroVeda My Today Dashboard](docs/screenshots/01_today_dashboard.png) | ![AstroVeda North & South Indian Kundli](docs/screenshots/02_birth_kundli.png) |

| Kundli Matchmaking — Composite Score & Numerology | AI Vedic Astrologer — Chart-Grounded Chat & Remedies |
| :---: | :---: |
| ![AstroVeda Kundli Matching & Compatibility](docs/screenshots/03_kundli_matching.png) | ![AstroVeda AI Astrologer Chat](docs/screenshots/04_ai_astrologer.png) |

---

## Key Features — Mobile & Web App (40 Live Vedic Astrology Endpoints)

Every route from `https://apiclay.com/api/astrology` **except `/yearly-report`** is wired up with responsive Material 3 layouts for **phones, tablets, desktops, and web browsers**:

| Suite | Endpoints Wired (`40` total) |
| :--- | :--- |
| **1. Birth Chart (Kundli) & AI Astrologer (5)** | `/charts` (North & South Indian Lagna Kundli), `/initial/chat`, `/bounty_query`, `/charts/ashtakavarga-extended`, `/rectify` |
| **2. Planetary Transits (Gochar), Dasha & Reports (5)** | `/transit`, `/transit-events`, `/lomanshadi`, `/my/report` (Rajyog, Sade Sati & Remedies), `/astrological-attributes` |
| **3. Compatibility & Kundli Matchmaking (2)** | `/compatibility` (Guna Milan & Multi-Sector), `/compatibility/upcoming` |
| **4. Numerology Studio & Lo Shu Grid (5)** | `/numerology/quick` (Interactive 3×3 Lo Shu Grid), `/numerology`, `/numerology/comprehensive`, `/numerology/check_number`, `/numerology/compare_names` |
| **5. Lal Kitab, Traditional Kitab & BNN (8)** | `/lal-kitab`, `/lal-kitab/comprehensive`, `/lal-kitab/transits`, `/traditional-kitab`, `/traditional-kitab/analyze`, `/bnn`, `/bnn/comprehensive`, `/bnn/transit` |
| **6. Karma, Astrocartography & Vastu Shastra (6)** | `/karma`, `/karma/relocation`, `/vastu`, `/vastu/assess`, `/vastu/goals`, `/vastu/goal` |
| **7. Ayurveda, Yoga, Meditation & Remedies (9)** | `/yoga/prescription`, `/yoga/plan`, `/meditation/prescription`, `/prakriti-questions`, `/prakriti-assessment`, `/vikriti-questions`, `/vikriti-check`, `/rudraksh`, `/gemstone` |

- **Consumer-Grade 3-Column Web Portal & Mobile Bottom Navigation**: Warm Temple Ivory & Saffron-Gold light theme (default) + optional Celestial Midnight dark mode toggle.
- **Authentic North Indian Diamond & South Indian Square Kundli**: Real ascendant sign numbers, 12-planet placements table, Vimshottari Mahadasha/Antardasha progress bars & 12-house Sarvashtakavarga strength chart.
- **Animated Compatibility Ring, 3×3 Lo Shu Grid & Lucky Number Verdict**: Rich visual score gauges, Chaldean vibration cards, and formatted Markdown **AI Astrologer** chat.
- **Bilingual English (`en`) & Hindi (`हिन्दी`)** toggle, 1-tap global/Indian city presets, optional Developer Mode (in Settings), and instant **Demo Preview Mode**.

---

## 1. Generate an ApiClay API Key (For Your AI Tool Only)

> **Prefer to follow along by video?** Watch the [Full Build Walkthrough & Demo (4:39)](https://www.youtube.com/watch?v=8X-SQXnJnMM) or the [Under-5-Minute Quick Build Demo (2:46)](https://www.youtube.com/watch?v=otoB-9Mj9PQ) to see every step below performed live.

> **Security Golden Rule:** Your **ApiClay API Key** (`apiclay_...`) stays **only** inside your local AI assistant settings (Antigravity / Claude Code / Cursor). **Never** paste a secret API key into mobile or web app code or commit it to GitHub. Your Flutter app uses **only** a safe, public **Client App ID (`app_...`)**.

1. Sign up free at [apiclay.com](https://apiclay.com/).
2. Open **Dashboard → API Keys** (`https://apiclay.com/dashboard/keys`).
3. Click **Create API Key**, name it (e.g., `mcp-dev`), and copy the generated key once.

---

## 2. Connect ApiClay Hosted MCP (`https://api.apiclay.com/v1/mcp`)

Connecting ApiClay's hosted MCP server lets **Antigravity, Claude Code, Cursor, or ChatGPT** search APIs, inspect all 40 Astrology schemas, run live test calls, and auto-create your Android, iOS, and Web Client Apps & Permission Groups automatically:

### Antigravity / Cursor / Windsurf (`mcp_config.json`)
Add to `~/.gemini/config/mcp_config.json` (or **Plugins → MCP Servers → + Custom** in Antigravity):
```json
{
  "mcpServers": {
    "apiclay": {
      "url": "https://api.apiclay.com/v1/mcp",
      "headers": {
        "Authorization": "Bearer YOUR_API_KEY"
      }
    }
  }
}
```

### Claude Code (1 Command)
```bash
claude mcp add --transport http apiclay https://api.apiclay.com/v1/mcp \
  --header "Authorization: Bearer YOUR_API_KEY"
```

### ChatGPT (Zero API Key — OAuth)
1. Open ChatGPT **Settings → Developer Mode** (turn ON).
2. Go to **Plugins → `+` → Add custom MCP server**.
3. Enter URL: `https://api.apiclay.com/v1/mcp`.
4. Choose **OAuth**, sign in to ApiClay, and click **Allow** (no API key needed).

### Auto-Create Your Mobile & Web Client Apps via MCP
Ask your connected AI assistant:
> *"Use `apiclay_client_app_create` to create Web, Android, and iOS Client Apps for `@astrology` with all 40 routes except `/yearly-report`, and give me my public `app_...` App IDs."*

*(Prefer the web UI? Open [apiclay.com/dashboard/client-apps](https://apiclay.com/dashboard/client-apps) → **Permission Groups** → select all 40 Astrology routes except `/yearly-report` → create one Client App each for Web, Android, and iOS to get your `app_...` IDs.)*

---

## 3. Run Locally (Android, iOS & Web)

### Instant Demo Mode (Zero Setup)
```bash
flutter pub get
flutter run
```
Explore all 40 Vedic Astrology screens immediately in Demo Preview Mode on Android, iOS Simulator, Chrome Web, or macOS/Windows — or tap the **Settings (gear)** icon inside the app to paste your public `app_...` App ID anytime.

### Live ApiClay Mode (via `dart_defines.json`)
```bash
flutter pub get
cp dart_defines.example.json dart_defines.json
# Edit dart_defines.json with your public App IDs (app_...) — this file is gitignored!
flutter run --dart-define-from-file=dart_defines.json
```

---

## 4. Build Production Release Files (Android, iOS & Web)

### A. Android Release Keystore + Signed APK / Google Play AAB

1. **Change the Application ID** in `android/app/build.gradle.kts` (`applicationId = "com.yourcompany.astroveda"`).
2. **Generate your release keystore** (keep the `.jks` file and passwords private — **never commit them**):
   ```bash
   # macOS / Linux (run from the astroveda_app/ root)
   keytool -genkey -v \
     -keystore android/astroveda-release-key.jks \
     -storetype JKS \
     -keyalg RSA -keysize 2048 -validity 10000 \
     -alias upload
   ```
   *(On Windows, run the same `keytool` command from PowerShell/CMD using your JDK `bin` directory.)*
3. **Create `android/key.properties`** from the template (already gitignored!):
   ```bash
   cp android/key.properties.example android/key.properties
   ```
   Edit `android/key.properties`:
   ```properties
   storePassword=YOUR_KEYSTORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=upload
   storeFile=astroveda-release-key.jks
   ```
   > `android/app/build.gradle.kts` automatically detects `android/key.properties` and signs release builds with your upload key. Without `key.properties`, it safely falls back to debug signing for local testing.
4. **Build Signed Release APK or Play Store App Bundle (AAB)**:
   ```bash
   # Google Play Store bundle (.aab)
   flutter build appbundle --release --dart-define-from-file=dart_defines.json

   # Direct installable Android APK (.apk)
   flutter build apk --release --dart-define-from-file=dart_defines.json
   ```
   Outputs:
   - `build/app/outputs/bundle/release/app-release.aab`
   - `build/app/outputs/flutter-apk/app-release.apk`

### B. iOS Release Build (App Store / TestFlight IPA)

1. Open `ios/Runner.xcworkspace` in **Xcode**.
2. Select **Runner → Signing & Capabilities**:
   - Change **Bundle Identifier** to your unique ID (e.g., `com.yourcompany.astroveda`).
   - Select your **Apple Development Team** (kept out of git by default).
3. Build the signed release archive:
   ```bash
   flutter build ipa --release --dart-define-from-file=dart_defines.json
   ```
   Output: `build/ios/ipa/*.ipa` (ready to upload via **Xcode Organizer** or **Transporter**).

### C. Web App Release Build (Firebase Hosting, Vercel, Cloudflare Pages, Netlify, GitHub Pages)

```bash
flutter build web --release --dart-define-from-file=dart_defines.json
```
Deploy the generated `build/web/` folder to any static web host — remember to add your live `https://yourdomain.com` origin to your Web Client App in ApiClay (`apiclay_client_app_add` or Dashboard → Client Apps). `localhost` works automatically with no origin entry.

---

## 5. Official ApiClay SDKs for Every Stack

Want to build an Astrology app in another framework using the same ApiClay MCP workflow?
- **Flutter / Dart (Android, iOS, Web)**: `flutter pub add apiclay` ([pub.dev/packages/apiclay](https://pub.dev/packages/apiclay))
- **Web (React, Next.js, Vue, Vanilla JS)**: `npm install @apiclay/web`
- **React Native & Expo**: `npm install @apiclay/react-native`
- **Capacitor / Ionic / Lovable**: `npm install @apiclay/capacitor`
- **Native iOS (SwiftPM)**: `https://github.com/apiclay/apiclay-ios`
- **Native Android (Kotlin / JitPack)**: `com.github.apiclay:apiclay-android:1.0.1`

---

## 6. Architecture & Testing

- **Clean Layered MVVM + Repository** (`lib/config`, `lib/domain`, `lib/data`, `lib/ui`)
- **Responsive Mobile & Web Layout** (`LayoutBuilder` 3-column portal on web/desktop, bottom navigation on mobile)
- **Persistent Device Pass Storage** (`SharedPrefsApiClayPassStore`)

Run static analysis and automated tests before opening a PR:
```bash
flutter analyze
flutter test
```

---

## License

MIT — see [LICENSE](LICENSE).
