# Security Assessment & Clearance Record — PlantLover

- **Application:** PlantLover (`plant_lover` v1.0.0+1)
- **Owner / Publisher:** DigiKnowHow ([https://digiknowhow.com.au/](https://digiknowhow.com.au/))
- **Android Application ID:** `au.com.digiknowhow.plantlover`
- **Analyzed By:** Antigravity (Google DeepMind Agentic AI Assistant; note: the specific underlying LLM runtime model version identifier is not exposed inside workspace metadata)
- **Assessment Date:** 2026-12-13
- **Assessment Scope:** Static code & configuration security review across Android manifest, Gradle signing/build config, local SQLite/Drift database, file storage (`PhotoStorage`), secret management (`SecureAiConfigRepository`), BYOK multimodal HTTP client (`HttpPlantAiAnalyzer`), input validation, logging, and automated unit/widget verification.

---

## Executive Clearance Summary

| Gate | Verdict | Notes |
| --- | --- | --- |
| **Application Code, Storage & Network Architecture** | **PASSED (Hardened)** | Hardened on 2026-12-13 with automated unit verification covering HTTPS enforcement, redirect blocking, input/MIME caps, extension allowlisting, backup opt-out, and path traversal protections. |
| **Google Play Store Production Release** | **CONDITIONAL** | Cleared for Play Console release **once the publisher completes the required release-signing & runtime verification conditions listed below** (most importantly provisioning `android/key.properties` so the `.aab` is not debug-signed). |

---

## Verified Security Controls

1. **Encrypted Credential Storage (`lib/features/ai/data/secure_ai_config_repository.dart`)**
   - User-supplied BYOK AI API keys are persisted via `flutter_secure_storage` (`FlutterSecureStorage(aOptions: AndroidOptions())`) rather than plain SQLite (`app_database.dart`) or unencrypted preferences.
   - `AiSettingsScreen` masks stored API keys (`maskedApiKey`: `sk-t••••6789`), defaults the key field to obscured input (`obscureText: true`, `autocorrect: false`, `enableSuggestions: false`), clears the text controller on save/removal, and provides a one-tap deletion flow (`clearConfig`).
   - `_humanReadableHttpError` in `http_plant_ai_analyzer.dart` strips/omits request authorization headers (`Authorization`, `x-goog-api-key`, `x-api-key`) and truncates upstream error strings to 160 characters.

2. **Transport Security & Anti-Redirect Controls (`android/app/src/main/res/xml/network_security_config.xml`, `ai_config.dart`, `http_plant_ai_analyzer.dart`)**
   - Android Network Security Config explicitly enforces `<base-config cleartextTrafficPermitted="false" />`, allowing cleartext `http://` strictly for local loopback / emulator addresses (`localhost`, `127.0.0.1`, `10.0.2.2`).
   - `AiProviderConfig.validated` and `AiProviderConfig.isConfigured` reject remote `http://` endpoints, reject URLs containing embedded `user:pass@` credentials (`uri.userInfo.isNotEmpty`), and block transmitting API keys over unencrypted non-loopback local network HTTP URLs.
   - `HttpPlantAiAnalyzer._sendPrompt` creates `http.Request` with `followRedirects = false` and `maxRedirects = 0` and explicitly rejects `3xx` responses, preventing credential forwarding across HTTP `307`/`308` redirects.

3. **Backup & Data Extraction Restrictions (`android/app/src/main/AndroidManifest.xml`, `data_extraction_rules.xml`)**
   - Sets `android:allowBackup="false"`, `android:fullBackupContent="false"`, and `android:dataExtractionRules="@xml/data_extraction_rules"` so private local SQLite data and device photos are excluded from ADB backups and unencrypted cloud/device transfers.
   - Broadcast receivers (`ScheduledNotificationReceiver`, `ScheduledNotificationBootReceiver`) are explicitly marked `android:exported="false"`. Only `MainActivity` (`MAIN`/`LAUNCHER`) is exported.

4. **Filesystem Isolation & Path Traversal Defense (`lib/core/storage/photo_storage.dart`)**
   - `AppPrivatePhotoStorage` persists only relative POSIX paths (`plant_photos/<uuid><ext>`, `plant_archive/<uuid><ext>`) inside the application documents directory.
   - `_resolveOwnedFile` normalizes paths, rejects `..` or absolute paths, enforces allowlisted subdirectories (`plant_photos/` or `plant_archive/`), and checks `p.isWithin(docsRoot, candidate)` after `p.canonicalize`.
   - `importPhoto` restricts saved filenames to UUID v4 basenames with an image extension allowlist (`{'.jpg', '.jpeg', '.png', '.webp', '.heic', '.heif'}`, defaulting otherwise to `.jpg`).

5. **SQL Injection, Payload Bounds & Prompt Injection Defense (`app_database.dart`, `http_plant_ai_analyzer.dart`)**
   - Database queries use Drift parameterized companions and parameterized `Variable` bindings in custom migration queries (no unsanitized SQL string concatenation).
   - Image uploads are bounded by `maxImageBytes = 10 * 1024 * 1024` (10 MiB) and `allowedImageMimeTypes`, and responses are capped at `maxResponseBytes = 1024 * 1024` (1 MiB).
   - User-provided plant names, questions, and previous check summaries sent for comparison are sanitized (`</plant_context_data>` stripped), length-bounded, and delimited inside `<plant_context_data>` with instructions treating enclosed text strictly as passive data.
   - Model JSON output is parsed statically (`parseAnalysisResponse`), `confidence` is mapped onto `AiConfidence`, `matched_species_id` is filtered against the bundled `Species` allowlist, and results render solely through Flutter text widgets (no HTML rendering, WebView, or dynamic code execution).

6. **Release Diagnostics (`lib/app/providers.dart`)**
   - Non-fatal diagnostic `debugPrint` statements are gated behind `if (kDebugMode)` so release builds do not emit unexpected error text to device logs.

---

## Findings Fixed During This Security Pass

| ID | Severity | Finding (Pre-Hardening) | Remediation Applied |
| --- | --- | --- | --- |
| SEC-01 | High | Remote `http://` URLs and embedded `user:pass@` URL credentials were accepted by `AiProviderConfig.validated`, risking cleartext API key transmission; `http.Client.post` could also follow redirects. | Required `https://` for remote hosts, disallowed embedded `userInfo`, disallowed API keys over non-loopback `http://`, and disabled redirects (`followRedirects = false`, `maxRedirects = 0`) in `HttpPlantAiAnalyzer`. |
| SEC-02 | Medium | `AndroidManifest.xml` omitted `android:allowBackup="false"`, `dataExtractionRules`, and `networkSecurityConfig`. | Added `network_security_config.xml`, `data_extraction_rules.xml`, and `allowBackup="false"` / `fullBackupContent="false"` in `AndroidManifest.xml`. |
| SEC-03 | Medium | Multimodal image bytes and response bodies lacked explicit upper size/MIME bounds before Base64 encoding/parsing; untrusted context in prompts lacked delimiter isolation. | Added 10 MiB image limit, MIME allowlist, 1 MiB response cap, and `<plant_context_data>` prompt delimiters. |
| SEC-04 | Low | `PhotoStorage.importPhoto` permitted arbitrary extensions (`<= 8` chars), and two `debugPrint` calls in `providers.dart` lacked `kDebugMode` guards. | Restricted extensions to an explicit image allowlist and guarded `debugPrint` calls with `kDebugMode`. |

---

## Residual Risks & Required Pre-Publish Conditions (Google Play Clearance Checklist)

To upgrade **Google Play Production Release** from **CONDITIONAL** to **CLEARED FOR PRODUCTION**, the publisher (`DigiKnowHow`) must verify all of the following external / release-ops controls before submitting to Google Play Console:

1. **[REQUIRED — BLOCKER] Provision Release Upload Keystore (`android/app/build.gradle.kts`)**
   - When `android/key.properties` is missing, `buildTypes.release` currently falls back to Android's debug signing key (`signingConfigs.getByName("debug")`) so local developer builds succeed.
   - **Action:** Generate your private upload keystore, configure `android/key.properties` (never commit either file to git), rebuild `flutter build appbundle --release`, and verify with `jarsigner` / `apksigner` that the `.aab` is signed with DigiKnowHow's upload key—not the Android debug certificate.
2. **Release R8 / ProGuard Obfuscation (Recommended)**
   - `buildTypes.release` currently relies on default plugin behavior without explicit `isMinifyEnabled = true` / `isShrinkResources = true` and consumer keep rules tested on-device. If you enable R8 minification/shrinking before publishing, verify `flutter_secure_storage`, `drift`/`sqlite3`, and `flutter_local_notifications` behavior on a physical release APK/AAB.
3. **At-Rest Local Database Encryption Scope (Informational)**
   - Plant records (`plant_lover.sqlite`) and photos live in Android app-private storage unencrypted at the SQLite layer (while API keys are encrypted via `flutter_secure_storage` / Android Keystore). This relies on Android's OS app sandbox and is standard for consumer local utilities unless protection against rooted devices is required (which would require SQLCipher).
4. **Google Play Data Safety & Privacy Policy Disclosure (`https://digiknowhow.com.au/`)**
   - Publish a privacy policy on `https://digiknowhow.com.au/` accurately stating that plant data and photos stay on-device by default, and that when the user configures BYOK AI credentials and triggers **Analyze** / **Scan**, the selected plant image and optional prompt/context are transmitted directly over HTTPS to the user-chosen AI provider (OpenAI, Google Gemini, Anthropic, OpenRouter, etc.) under that provider's terms.
5. **Physical Device Runtime Verification**
   - Automated tests in this repository verify business logic, database migrations, storage traversal protections, quota flows, and HTTP protocol serialization using test doubles (`PhotoPicker`, `ReminderScheduler`, `AiConfigRepository`, `MockClient`). Execute an interactive end-to-end smoke test (camera/gallery picker, `SecureAiConfigRepository`, real HTTPS BYOK AI scan, notifications, and archive/clear quota recovery) on a physical Android device using the release-signed build.
