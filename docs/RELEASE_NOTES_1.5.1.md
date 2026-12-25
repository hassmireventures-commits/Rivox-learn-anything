# Rivox 1.5.1 (build 38)

**Release date:** 2026-12-25
**Version:** 1.5.1
**Version code:** 38 (build 37 / 1.5.0 was uploaded as a Play Console Production draft on 2026-12-20)
**Package:** `com.aiquiz.ai_quiz_app`

This release ships the Material 3 UI-level update on top of the 1.5.0 feature set (Instant Scan-to-Quiz Lens, Visual Concept Mastery Map, shareable completion cards with the Play Store link, and polite in-app review prompts). Release builds read private settings from `tool/.local_dart_defines.json` and sign with `android/key.properties`.

Build command:

```text
flutter build appbundle --release --dart-define-from-file=tool/.local_dart_defines.json
```

(upload keystore via `android/key.properties`)

## Quality gate (2026-12-25)

| Check | Result |
|-------|--------|
| Release hygiene (`dart run tool/check_release_hygiene.dart`) | Passed |
| Localisation analysis (`dart analyze lib/l10n`) | No issues found |
| Project-wide `flutter analyze --no-fatal-infos` | 0 errors, 0 warnings (1 pre-existing `deprecated_member_use` info on `encryptedSharedPreferences` in `lib/data/secure/secure_key_storage.dart:8`) |
| Full `flutter test --no-pub` (on `feat/ui-level-update` `8eff9cf`) | 979 passed, 12 pre-existing skipped, 0 failed (including 46 tests in `test/ui_invariants/screens/ui_update_screens_test.dart`) |
| Version bump check (`flutter test test/widget_test.dart --no-pub`) | Passed after bumping to `1.5.1+38` |

## Play Console, What's new (English, under 500 characters)

```text
Instant Scan-to-Quiz Lens: snap notes or textbook pages, review the text, and generate a quiz straight away.

Visual Concept Mastery Map: see Mastered, Developing, and Focus-needed topics in one local-first view and practise weak spots in one tap.

Material 3 UI refresh: unified Voice Interview design, sharper light and dark mode contrast, RTL layout polish, and shareable completion cards.
```

(393 characters)

## Changes since 1.5.0 (build 37)

- **Light-mode header icon contrast & History polish:** Removed hardcoded white icon overrides in `SettingsScreen` and `HistoryScreen`, migrated the History count pill, badges, text roles, and RTL `BorderDirectional` accents onto `GlassSurfaceCard`, `RivoxBadge`, `RivoxRadius`, and `Theme.of(context).textTheme`, and preserved accessible labels on rows and delete buttons.
- **Voice Interview unified on Material 3 tokens:** Replaced hardcoded dark-neon backgrounds, glows, and `#00E5FF` accents across `VoiceInterviewTheme`, `VoiceInterviewHubScreen`, `InterviewVoiceInputBar`, `ResultsScreen` (`voiceResults` card), and `QuizPlayScreen` (`_voiceInterview`) with Material 3 `ColorScheme` roles, `RivoxGradientHeader`, `GlassSurfaceCard`, `RivoxAlert`, `RivoxButton`, `GradientPrimaryButton`, and `MediaQuery.maybeDisableAnimationsOf(context)` reduced-motion guards.
- **ShareCard & SplashScreen contrast:** Moved `ShareCard` to `AppTheme.barColor(scheme)` / `AppTheme.onBarColor(scheme)` and `SplashScreen` to `scheme.surface` with `RivoxAlert` and `RivoxButton` while preserving the `360x450` card geometry and bootstrap flow.
- **Shared widgets, l10n, & design-system lint allowlist:** Updated `DashboardChartCard`, `ApiLimitDialog`, `GenerationOverlay`, `StudyPlanScreen`, `CreateQuizScreen`, `ChatScreen`, `LearnScreen`, and `PathDetailScreen` off raw colours, shadows, and radii; localised `youConceptMapTitle` and `youConceptMapSubtitle` across all 14 ARB files; shrank `test/design_system_lint_allowlist.txt` from 50 entries (191 violations) to 26 entries (78 violations); and added 46 UI-invariant and worst-case stress tests in `test/ui_invariants/screens/ui_update_screens_test.dart`.
- **Release metadata:** Bumped version to `1.5.1+38` in `pubspec.yaml`, `AppConstants.appVersion`, and `test/widget_test.dart`.
