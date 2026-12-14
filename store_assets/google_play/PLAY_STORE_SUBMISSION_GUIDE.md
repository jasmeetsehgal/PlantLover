# Google Play Store Publishing Guide — PlantLover

- **Publisher:** DigiKnowHow ([https://digiknowhow.com.au/](https://digiknowhow.com.au/))
- **Application ID:** `au.com.digiknowhow.plantlover`
- **Target SDK / Min SDK:** Android 16 (`targetSdk = 36`) / Android 7.0 (`minSdk = 24`)
- **Merged Permissions:** `INTERNET`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE` (plus internal AndroidX `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`)

---

## Step 1 — Create Your Private Upload Keystore (Required Blocker)

Right now, local builds fall back to `CN=Android Debug` because `android/key.properties` does not exist yet. Google Play rejects debug-signed bundles, so generate your permanent upload keystore once and **back it up safely outside git** (`android/key.properties` and `*.jks` are already gitignored):

1. Open Terminal in `/Users/jasmeetsingh/Documents/git/plantLover` and run (enter a strong password when prompted):
   ```zsh
   /opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home/bin/keytool -genkey -v \
     -keystore android/upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties` (replacing the two passwords with the password you chose above):
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=upload
   storeFile=../upload-keystore.jks
   ```
3. Rebuild the signed release Android App Bundle (`.aab`):
   ```zsh
   JAVA_HOME=/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home \
   ANDROID_HOME=/opt/homebrew/share/android-commandlinetools \
   flutter build appbundle --release
   ```
4. Verify the `.aab` is signed by **your** upload key (NOT `Android Debug`):
   ```zsh
   /opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home/bin/jarsigner -verify -verbose -certs \
     build/app/outputs/bundle/release/app-release.aab | grep -E "CN=|jar verified"
   ```
   Confirm `CN=` matches the organization/name you entered in Step 1 (and NOT `Android Debug`).

---

## Step 2 — Host Your Privacy Policy Page

Publish the text in `store_assets/google_play/PRIVACY_POLICY.md` on DigiKnowHow's website (for example `https://digiknowhow.com.au/plantlover-privacy`) so the public URL returns HTTP 200 without login.

---

## Step 3 — Store Listing Assets & Copy (Ready to Paste)

### Graphics Already Generated
- **App icon (512 × 512 PNG):** `store_assets/google_play/app_icon_512x512.png`
- **Feature graphic (1024 × 500 PNG):** `store_assets/google_play/feature_graphic_1024x500.png`
- **Phone screenshots (at least 2 required):** Install `build/app/outputs/flutter-apk/app-release.apk` on your Android phone and capture 4–6 clean screenshots (`Today`, `Plants`, `Plant detail & progress`, `AI scan results`, `Settings / Storage`).

### Copy for Google Play Console → Main store listing
- **App name:** `PlantLover`
- **Default language:** `English (United States)` or `English (Australia)`
- **App or game:** `App`
- **Free or paid:** `Free` (or your preference)
- **Category:** `House & Home` (or `Lifestyle`)
- **Website:** `https://digiknowhow.com.au/`

- **Short description (78 / 80 chars):**
  `Manage plants, schedule maintenance tasks, and track photo health with BYOK AI.`

- **Full description:**
  ```text
  PlantLover is built for plant lovers to manage their plants, add custom maintenance tasks, schedule recurring care, and track plant health over time.

  KEY FEATURES
  • Organize Plants by Location: Keep every plant catalogued with custom locations (or automatic sequential tags like Location 01, Location 02).
  • Maintenance Task Scheduling: Add tasks for plant maintenance—watering, misting, feeding, pruning, repotting, inspection, or custom care routines—with automatic next-due scheduling.
  • Multi-Photo Health Timeline & Progress: Capture multiple photos per plant and location, and compare earlier checks against follow-ups weeks later.
  • Optional BYOK AI Plant Scan & Diagnosis: Connect your own OpenAI/ChatGPT, Google Gemini, Anthropic Claude, OpenRouter, or local Ollama endpoint using your own API key (encrypted locally on-device) to analyze leaf photos using your plant's name, species, location, and notes.
  • Smart Local Storage Control: Track active and archived photo storage starting with a customizable 500 MB limit, with easy Archive, Clear, or Increase options.
  • Opt-In Local Reminders & Achievements: Receive gentle local care notifications without accounts, cloud tracking, or ads.
  ```

---

## Step 4 — Google Play Console App Content & Data Safety Answers

- **Privacy Policy:** Enter your hosted DigiKnowHow URL (from Step 2).
- **Ads:** `No, my app does not contain ads` (no AdMob / `AD_ID`).
- **App Access:** `All functionality is available without special access` (AI scanning is an optional BYOK feature; explain in review notes if asked that users can bring their own API key in Settings → AI provider & API key, while all core catalogue, task scheduling, reminders, and photo history work 100% offline without keys).
- **Content Rating (IARC):** Household utility / no sensitive content → typically `Everyone` / `3+`.
- **Target Audience:** `13+` / `18+` (standard general audience plant care tool, not designed specifically for children).
- **Financial Features:** None.
- **Data Safety Form:**
  - Does your app collect or share any required user data types? **No** — all core plant data stays locally on device and DigiKnowHow does not collect user data. *(Note in Play Data Safety guidance: user-initiated third-party BYOK transmissions directly from the user's own API key/endpoint should be disclosed accurately alongside your Privacy Policy, and ensure no analytics/ads SDKs are present.)*
  - Local encryption in transit: **All remote AI traffic enforces HTTPS via Android Network Security Config.**

---

## Step 5 — Upload & Publish in Google Play Console

1. Open [Google Play Console](https://play.google.com/console) under DigiKnowHow's verified developer account.
2. Click **Create app**, fill details, and complete **App content** tasks (`Privacy policy`, `Ads`, `App access`, `Content ratings`, `Target audience`, `Data safety`, `Government apps` -> No, `Financial features` -> None).
3. Go to **Testing → Internal testing** (recommended first) and upload `build/app/outputs/bundle/release/app-release.aab` (signed with your Step 1 upload keystore). Verify Play App Signing enrollment on upload.
4. Test the Internal Testing Play Store link on a physical Android device (check notifications, photo picking, storage dialog, and optional AI scan).
5. Complete **Store settings** and **Main store listing** (`app_icon_512x512.png`, `feature_graphic_1024x500.png`, phone screenshots, descriptions).
6. Promote to **Closed testing** (if Google Play requires 12 opted-in testers for 14 days for new personal accounts; verified organization accounts for DigiKnowHow can often proceed directly once verified) and then **Production → Create new release → Rollout**.
