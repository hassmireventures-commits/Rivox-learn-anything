# Rivox 1.4.0 (build 36)

**Release date:** 2026-12-15
**Version:** 1.4.0
**Version code:** 36 (previous Production upload was 34; build 35 was used for B92 testing)
**Package:** `com.aiquiz.ai_quiz_app`

This release delivers clean Google Material 3 tonal UI across Home, navigation, cards, and banners, B92 lightweight account and goal cloud sync (`users/{uid}`), and updated NVIDIA NIM models for Built-in AI generation, fallback, vision, cloud OCR, and 2048-d library embeddings. Release builds read private settings from `tool/.local_dart_defines.json` and sign with `android/key.properties`.

Build command:

```text
flutter build appbundle --release --dart-define-from-file=tool/.local_dart_defines.json
```

(upload keystore via `android/key.properties`)

**AAB:** `build/app/outputs/bundle/release/app-release.aab`, **103.4 MB** (`108,466,500` bytes), built 2026-12-15 (`630.9s`), signed with the upload keystore (`jarsigner -verify`: `jar verified.`). SHA-256: `2e3eb6ce679434b7ac0c600fd15a5d087f463e5466c90b5432a89e28d898728f`.

## Quality gate (2026-12-15)

| Check | Result |
|-------|--------|
| Release hygiene (`dart run tool/check_release_hygiene.dart`) | Passed |
| Localisation analysis (`dart analyze lib/l10n`) | No issues found |
| Project-wide `flutter analyze --no-fatal-infos` | 0 errors, 0 warnings (1 pre-existing `deprecated_member_use` info on `encryptedSharedPreferences` in `lib/data/secure/secure_key_storage.dart`) |
| Full `flutter test` | 912 passed, 12 skipped (10 Linux-only golden tests in `test/goldens/baseline_goldens_test.dart`, 2 live API-key probes), 0 failed |
| Live NVIDIA services probe (`test/nvidia_live_probe_test.dart`) | 4 passed, 0 failed (vision `full=true` in 1s, cloud OCR, safety, 2048-d semantic embeddings) |
| Live LLM probe (`test/model_generation_live_probe_test.dart`) | Primary router chain 10.0/10 across 9 tasks; fallback model (`nvidia/nemotron-3-ultra-550b-a55b`) 10.0/10 across 9 tasks |
| Physical Android device / live Play Console QA | Pending on-device install check |

## Play Console, What's new (English, under 500 characters)

```text
Cleaner Material 3 design: flat tonal surfaces, refined Home cards, and grounded edge-to-edge navigation in light and dark modes.

Account & goal cloud sync: sign in to back up and restore your profile, goals, and study preferences across devices, plus in-app account deletion.

Reliability & AI updates: upgraded Built-in AI, photo question reading, cloud OCR, and library search models for faster, more reliable responses.
```

(434 characters)

### Release checklist (Play Console & Firebase)

1. Deploy `firestore.rules` (`firebase deploy --only firestore:rules`) so signed-in users can read/write `users/{uid}` in Firestore (`hosting/delete-account` is already live at `https://learn-anything-43970.web.app/delete-account`).
2. In Play Console **Data safety** and **Account deletion**, confirm the `users/{uid}` sync fields and set the account deletion URL to `https://learn-anything-43970.web.app/delete-account`.
3. Upload `build/app/outputs/bundle/release/app-release.aab` to Play Console (Internal testing or Production) and paste the English What's new block above.
4. Update Play Store listing screenshots if desired to show the new Material 3 Home UI.

## Changes since 1.3.0 (build 34)

- **Clean Material 3 UI (`fix/m3-clean-ui`):** Replaced artificial multi-stop gradients, header orbs, tilted card watermarks, floating nav pill shadows, and gradient banners/progress bars with flat Material 3 tonal surfaces (`surface`, `surfaceContainerLow`, `surfaceContainerHigh`), `1dp` `outlineVariant` hairlines, solid `primary` `Start` button, upright `primaryContainer` icon tiles, `FilledButton.tonal` secondary actions, and edge-to-edge `NavigationBar`.
- **Lightweight account and goal cloud sync (`B92`):** Added `LightweightCloudSyncService` (`users/{uid}`), startup `pendingSync` retry, one-tap restore in onboarding, an always-visible **Account & Goal Sync** card in Settings with manual sync and account deletion, updated `firestore.rules`, privacy policy, and `hosting/delete-account/index.html`.
- **AI model & reliability updates:** Switched `BuiltInAiConfig.defaultModel` to `nvidia/nemotron-3.5-lightning-30b-a3b` and `fallbackModel` to `nvidia/nemotron-3-ultra-550b-a55b`; replaced retired `meta/llama-3.2-11b-vision-instruct` (vision), `nvidia/nemotron-parse` (OCR), and `nvidia/nemotron-3-embed-1b` (embeddings) with `nvidia/nemotron-3-nano-omni-30b-a3b-reasoning`, `nvidia/nemotron-3.5-super-vl-120b-a12b`, and `nvidia/nemotron-3.5-embed-1b` (2048-d); updated `AppConstants.appVersion` to `1.4.0`.
