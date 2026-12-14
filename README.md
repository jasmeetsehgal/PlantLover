# PlantLover

Built for plant lovers to manage their plants, add custom plant maintenance tasks, schedule recurring care reminders, and track location-based health photos with optional Bring-Your-Own-Key (BYOK) AI plant identification and diagnosis.

- **Owner / Publisher:** DigiKnowHow ([https://digiknowhow.com.au/](https://digiknowhow.com.au/))
- **Android Application ID:** `au.com.digiknowhow.plantlover`

## Features

- Add and manage plants by location (auto-assigned unique `Location 01..n` if omitted)
- Add custom tasks for plant maintenance (watering, feeding, pruning, repotting, inspection, or custom routines) and schedule recurring care reminders
- Multi-photo timeline per plant & location with AI health progress comparisons over time
- Built-in storage manager starting at 500 MB with Increase, Archive, and Clear controls
- Opt-in local care notifications and care-streak achievements
- BYOK AI support (OpenAI/ChatGPT-compatible, Google Gemini, Anthropic Claude, OpenRouter, Ollama) with encrypted API key storage and botanical diagnostic prompting

## Building for Google Play Store

1. Generate an upload keystore (keep it outside git):
   ```zsh
   keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties` (already gitignored):
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=upload
   storeFile=../upload-keystore.jks
   ```
3. Build the signed Android App Bundle (`.aab`) and APK:
   ```zsh
   flutter build appbundle --release
   flutter build apk --release
   ```

## Security Review & Clearance

- **Assessed By:** Antigravity (Google DeepMind Agentic AI Assistant — specific underlying runtime model version identifier is not exposed in workspace metadata)
- **Assessment Date:** 2026-12-13
- **Detailed Report & Clearance Matrix:** See [SECURITY.md](SECURITY.md).
- **Clearance Status:**
  - **Application Code & Manifest Architecture:** **PASSED (Hardened)**
  - **Google Play Store Production Release:** **CONDITIONAL** — requires provisioning your private release upload keystore in `android/key.properties` (and verifying the rebuilt `.aab` signature, physical-device smoke test, and Play Data Safety declaration before Play Console upload).
