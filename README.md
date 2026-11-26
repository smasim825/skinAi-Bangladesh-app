# SkinAI Bangladesh — Flutter Mobile App

Production-quality Flutter mobile client for **SkinAI Bangladesh**, an AI-assisted dermatological screening and triage platform.

- **Cloud Backend & Web Repo:** https://github.com/rafilovestosuffer/SkinAI-Bangladesh
- **Live Cloud Inference Server:** https://rafilovestosuffer-skinai-bd.hf.space
- **Backend API Contract:** See [`BACKEND_INTEGRATION.md`](BACKEND_INTEGRATION.md)

---

## Architecture

- **Thin Client + Cloud AI Inference:** All ML inference (`BD-SkinNet`, Swin Transformer + CBAM) runs on the cloud server. No model weights or TensorFlow/PyTorch runtimes are bundled in the Flutter app.
- **Clean Feature-Based Structure (`lib/`):**
  - `core/config/` — Environment-based API URL & timeouts (`--dart-define` / `--dart-define-from-file=.env`)
  - `core/network/` — Centralized `Dio` client, typed `ApiException`, connectivity monitoring
  - `core/router/` — `GoRouter` navigation with bottom navigation shell
  - `core/theme/` — Calm healthcare Material 3 theme
  - `core/localization/` — Bilingual English & Bengali (`বাংলা`) support
  - `features/splash/` — Server health check (`/health`) & startup routing
  - `features/onboarding/` — Purpose, medical disclaimer, and privacy consent
  - `features/home/` — Dashboard, How It Works, 7-condition Health Info, About
  - `features/screening/` — Camera/gallery capture, crop, EXIF-stripped JPEG compression (<= 2 MB), upload progress, cloud inference, and result display with optional doctor review polling
  - `features/history/` — Local metadata & `case_id` history (never stores raw skin images)
  - `features/hospitals/` — District-based Bangladesh hospital finder (OpenStreetMap Overpass API + DGHS division fallback)
  - `features/profile/` — Language switch, backend diagnostics, and transparent status of pending backend integrations

---

## Prerequisites

- **Flutter SDK:** 3.47+ (Dart 3.10+)
- **Android SDK:** API 35 (with JDK 17+)
- **iOS (optional, macOS):** Xcode 16+ & CocoaPods

---

## Setup & Running Locally

1. **Clone the repository:**
   ```bash
   git clone https://github.com/smasim825/skinAi-Bangladesh-app.git
   cd skinAi-Bangladesh-app
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure environment variables:**
   ```bash
   cp .env.example .env
   ```
   Edit `.env` if you want to point to a custom backend URL (default is `https://rafilovestosuffer-skinai-bd.hf.space`).

4. **Run tests & static analysis:**
   ```bash
   flutter analyze
   flutter test
   ```

5. **Run on an Android/iOS device or emulator:**
   ```bash
   flutter run --dart-define-from-file=.env
   ```

6. **Run on Chrome Web with automatic Hot Reload (fixed port `8250`):**
   ```bash
   ./scripts/dev_web.sh
   ```
   *(Automatically triggers Hot Reload whenever any file in `lib/` changes.)*

7. **Run the included `SkinBD` Python backend (`backend/`) + Flutter app together:**
   ```bash
   ./scripts/run_all.sh
   ```
   Or target a specific device (such as the iPhone 17 Simulator):
   ```bash
   ./scripts/run_all.sh 1270A9B2-DB77-470E-AF2F-CDBD8DEEB89B
   ```

---

## Building the Release Android APK

```bash
flutter build apk --release --dart-define-from-file=.env.example
```

The generated APK will be at:
`build/app/outputs/flutter-apk/app-release.apk`

To build an App Bundle (AAB) for Google Play:
```bash
flutter build appbundle --release --dart-define-from-file=.env.example
```

---

## Security & Privacy Notes

- All API calls use HTTPS.
- No API keys or secrets are stored in source code or committed to Git.
- Uploaded images are compressed and stripped of EXIF/GPS metadata before upload.
- Raw skin images are never saved in local screening history.
- The app explicitly states that AI results are preliminary screening information and not a medical diagnosis.
