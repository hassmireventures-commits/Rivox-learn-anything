# Rivox 1.5.0 (build 37)

**Release date:** 2026-12-16
**Version:** 1.5.0
**Version code:** 37 (previous build was 36)
**Package:** `com.aiquiz.ai_quiz_app`

This release adds the Instant Scan-to-Quiz Lens fast-path (`B34` follow-up), the local-first Visual Concept Mastery Map (`B62` UI surfacing), `B58` shareable path and quiz completion cards with the Play Store link, and polite throttled in-app review prompts (`in_app_review`). Release builds read private settings from `tool/.local_dart_defines.json` and sign with `android/key.properties`.

Build command:

```text
flutter build appbundle --release --dart-define-from-file=tool/.local_dart_defines.json
```

(upload keystore via `android/key.properties`)

**AAB:** `build/app/outputs/bundle/release/app-release.aab`, **103.6 MB** (`108,654,147` bytes), built 2026-12-16 (`1203.5s` Gradle `bundleRelease`), signed with the upload keystore (`jarsigner -verify`: `jar verified.`). SHA-256: `363e3badb1d85dac76671956bbc62710a2e4c966dc16e3330c2c22ff767f7602`.

## Quality gate (2026-12-16)

| Check | Result |
|-------|--------|
| Release hygiene (`dart run tool/check_release_hygiene.dart`) | Passed |
| Localisation analysis (`dart analyze lib/l10n`) | No issues found |
| Project-wide `flutter analyze --no-fatal-infos` | 0 errors, 0 warnings (1 pre-existing `deprecated_member_use` info on `encryptedSharedPreferences` in `lib/data/secure/secure_key_storage.dart:8:17`) |
| Full `flutter test --no-pub` | 933 passed, 12 skipped (10 Linux-only golden tests in `test/goldens/baseline_goldens_test.dart`, 2 live API-key probes in `test/model_generation_live_probe_test.dart` and `test/nvidia_live_probe_test.dart`), 0 failed |
| Physical Android device / live Play Console QA | Pending on-device install check |

## Play Console, What's new (English, under 500 characters)

```text
Instant Scan-to-Quiz Lens: snap a textbook page, whiteboard, or notes, review the extracted text, and generate a quiz straight away without saving to your Library first.

Visual Concept Mastery Map: see your Mastered, Developing, and Focus-needed topics in one local-first view and jump into weak-topic practice in one tap.

Shareable completion cards and reliability: share finished paths and quiz milestones with friends, plus polite review prompts and stability updates.
```

(473 characters)

### Release checklist (Play Console & Firebase)

1. Confirm `firestore.rules` and `hosting/` changes for `https://learn-anything-43970.web.app` are deployed (`hosting/delete-account` is live at `https://learn-anything-43970.web.app/delete-account`).
2. Upload `build/app/outputs/bundle/release/app-release.aab` to Play Console (Internal testing or Production) and paste the English What's new block above.
3. Keep the main Play Store listing untouched; any additive Custom Store Listings (`docs/store/CUSTOM_STORE_LISTINGS.md`) remain separate.

## Changes since 1.4.0 (build 36)

- **Instant Scan-to-Quiz Lens (`B34` follow-up):** Added `ScanToQuizContract` (`lib/features/library/presentation/scan_to_quiz_contract.dart`), `instantQuizMode` (`?instantQuiz=1` in `app_router.dart`), and a `Generate quiz now` fast-path in `CameraScanScreen` (reusing `OcrService` and `CloudOcrService`), wired into `CreateQuizScreen` (`groundingText`, `generationMode: 'grounded'`), My Library, Home Ask shortcuts, and Chat while preserving the existing multi-page `Add to Library` flow.
- **Visual Concept Mastery Map (`B62` UI surfacing):** Added `ConceptMasteryMap` (`lib/core/knowledge_graph/concept_mastery_map.dart`) and Material 3 `ConceptMasterySummaryCard` / `ConceptMasteryExplorerSheet` (`lib/shared/widgets/dashboard/concept_mastery_map_view.dart`) backed purely by local `LearnerMemoryService.compute()` (zero AI or network calls), grouping topics into Mastered (`>= 80%`), Developing (`50-79%`), and Focus needed (`< 50%` or in `frequentlyMissed`), showing connected Library source counts, and surfacing one-tap `Practise weak topic` CTAs in Progress, Insights, and You.
- **Shareable completion cards (`B58`):** Extended `ShareCard` (`footerLine`), `shareCardAsImage` (`shareText`), and `buildPathCompletionShareCard` / `buildPathCompletionShareText` (`lib/shared/widgets/share_card.dart`) so path completion and quiz result image shares include `https://play.google.com/store/apps/details?id=com.aiquiz.ai_quiz_app`.
- **Polite in-app review prompts:** Added `in_app_review` (`^2.0.12`) and `InAppReviewService` (`lib/core/services/in_app_review_service.dart`) with local JSON throttling (30-day cooldown, lifetime cap of 3 prompts, `isAvailable()` check before consuming quota), triggered only after positive moments (completed non-demo quiz `>= 80%`, active 7-day+ streak, or completed learning path) in `ResultsScreen`, `AchievementUnlockListener`, and `PathDetailScreen`.
- **Release metadata:** Bumped version to `1.5.0+37` in `pubspec.yaml`, `AppConstants.appVersion`, and `test/widget_test.dart`, and marked `B58` done (`2026-12-16`) in `docs/BACKLOG.md`.
