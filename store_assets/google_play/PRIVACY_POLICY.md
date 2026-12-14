# Privacy Policy — PlantLover

**Effective Date:** 2026-12-13  
**Publisher:** DigiKnowHow  
**Website:** [https://digiknowhow.com.au/](https://digiknowhow.com.au/)  
**Package ID:** `au.com.digiknowhow.plantlover`

## 1. Overview

PlantLover is an offline-first household plant-care and maintenance companion built for plant lovers to manage their plants, add plant maintenance tasks, schedule local reminders, and track photo health over time.

## 2. Data Stored Locally on Your Device

By default, all data you create in PlantLover stays exclusively on your device:

- **Plant profiles & maintenance history:** Plant names, locations, species selections, notes, care tasks, completion timestamps, and unlocked achievements are stored locally in an on-device SQLite database (`plant_lover.sqlite`).
- **Photos:** Plant photos captured or selected from your gallery are copied into app-private device storage (`plant_photos/` and `plant_archive/`) within user-controlled storage limits.
- **Preferences & reminders:** Notification preferences and storage limits are saved locally on your device. Local notifications are scheduled solely on-device without external push servers.

DigiKnowHow does **not** operate user accounts, cloud sync, advertising SDKs, analytics trackers, or developer-owned servers collecting your personal data.

## 3. Optional Bring-Your-Own-Key (BYOK) AI Scanning

PlantLover allows you to optionally configure your own third-party AI API endpoint and key (for example OpenAI/ChatGPT, Google Gemini, Anthropic Claude, OpenRouter, or a self-hosted endpoint):

- **Encrypted local key storage:** Your API endpoint, model name, and API key are stored locally using OS-backed encrypted storage (`FlutterSecureStorage` / Android Keystore) and are never uploaded to DigiKnowHow.
- **User-initiated requests only:** Only when you configure an AI provider and explicitly tap **Test connection**, **Analyze photo with AI**, or **Scan & diagnose with AI** does the app transmit your selected plant photo and any entered plant context (name, species, location, notes, or prompt) directly over HTTPS from your device to the AI endpoint you configured.
- **Third-party provider terms:** Requests sent to a third-party AI provider are governed by that provider's privacy policy and terms of service.

## 4. Permissions Used

- **Internet (`INTERNET`):** Used solely when you configure your own AI endpoint and trigger a connection test or plant photo scan.
- **Notifications (`POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`):** Optional permissions used solely to deliver local care reminders you choose to enable.

PlantLover does **not** include the Advertising ID (`AD_ID`), analytics trackers, or background location tracking.

## 5. Data Deletion

- You can remove saved AI credentials anytime in **Settings → AI provider & API key → Remove saved AI configuration**.
- You can clear archived/older photos anytime in **Settings → Photo storage**, delete individual plants/photos inside the app, or uninstall PlantLover to erase all locally stored app data.

## 6. Contact

For privacy or support inquiries, please reach out via [https://digiknowhow.com.au/](https://digiknowhow.com.au/).
